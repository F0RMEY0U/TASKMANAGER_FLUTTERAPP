import 'dart:async';
import 'dart:convert';

import 'package:eventflux/eventflux.dart';

import 'remote_backend_service.dart';

/// Поток событий сервера (SSE). Работает, пока приложение на экране и
/// выбран профиль. События лишь подсказывают, что перечитать: данные
/// по-прежнему приходят через обычные запросы.
class RealtimeService {
  RealtimeService._();

  static final RealtimeService instance = RealtimeService._();

  final RemoteBackendService _remote = RemoteBackendService.instance;
  final StreamController<int?> _accountChanges =
      StreamController<int?>.broadcast();

  EventFlux? _client;
  String? _profileId;
  int _generation = 0;
  bool _sawFirstReady = false;
  Timer? _restartTimer;

  /// Сервер старой версии без `/events`: до перезапуска приложения не
  /// пытаемся подключаться снова.
  bool _unsupported = false;

  /// Номер версии личных данных, сохранённой другим устройством; `null` —
  /// «проверь, не изменилось ли что-то, пока не было связи».
  Stream<int?> get accountChanges => _accountChanges.stream;

  /// Подключается к текущему профилю или переподключается, если профиль
  /// сменился.
  Future<void> start() async {
    if (_unsupported) {
      return;
    }
    final profileId = await _remote.loadCurrentUserId();
    if (profileId == null || profileId.isEmpty) {
      await stop();
      return;
    }
    if (_client != null && profileId == _profileId) {
      return;
    }

    await stop();
    Map<String, String>? headers;
    try {
      headers = await _remote.eventStreamHeaders();
    } catch (_) {
      headers = null;
    }
    if (headers == null) {
      return;
    }
    _profileId = profileId;
    _sawFirstReady = false;
    _connect(headers);
  }

  Future<void> stop() async {
    _restartTimer?.cancel();
    _restartTimer = null;
    _generation++;
    _profileId = null;
    final client = _client;
    _client = null;
    await client?.disconnect();
  }

  void _connect(Map<String, String> headers) {
    final generation = ++_generation;
    final client = EventFlux.spawn();
    _client = client;

    client.connect(
      EventFluxConnectionType.get,
      _remote.eventsUri.toString(),
      header: headers,
      autoReconnect: true,
      reconnectConfig: ReconnectConfig(
        mode: ReconnectMode.exponential,
        interval: const Duration(seconds: 1),
        maxBackoff: const Duration(seconds: 30),
        maxAttempts: 1000,
        // Сервер присылает пустой комментарий каждые 25 секунд.
        connectionTimeout: const Duration(seconds: 70),
        // Поток закрывается вместе с истечением токена; при переподключении
        // нужен свежий.
        reconnectHeader: () async =>
            await _remote.eventStreamHeaders() ?? headers,
      ),
      onSuccessCallback: (response) {
        response?.stream?.listen((event) {
          if (generation == _generation) {
            _handleEvent(event.event, event.data);
          }
        });
      },
      onError: (error) {
        if (generation == _generation) {
          _handleError(error);
        }
      },
    );
  }

  void _handleError(EventFluxException error) {
    switch (error.statusCode) {
      case 404:
        _unsupported = true;
        unawaited(stop());
      case 401:
      case 403:
        // Токен отозван или устарел: через паузу подключаемся с новым.
        _restartTimer?.cancel();
        _restartTimer = Timer(const Duration(seconds: 5), () async {
          final generation = _generation;
          Map<String, String>? headers;
          try {
            headers = await _remote.eventStreamHeaders(forceRefresh: true);
          } catch (_) {
            headers = null;
          }
          if (generation != _generation) {
            return;
          }
          await _client?.disconnect();
          if (headers == null) {
            await stop();
            return;
          }
          _connect(headers);
        });
    }
  }

  void _handleEvent(String name, String rawData) {
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(rawData);
      data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      data = <String, dynamic>{};
    }

    switch (name) {
      case 'task.changed':
        final taskId = data['taskId'];
        if (taskId is String) {
          unawaited(_remote.applyRemoteTaskChange(taskId).catchError((_) {}));
        }
      case 'task.removed':
        final taskId = data['taskId'];
        if (taskId is String) {
          unawaited(_remote.applyRemoteTaskRemoval(taskId).catchError((_) {}));
        }
      case 'friends.changed':
      case 'profile.changed':
        unawaited(_remote.refreshAfterRemoteChange().catchError((_) {}));
      case 'account.changed':
        _accountChanges.add((data['version'] as num?)?.toInt());
      case 'ready':
      case 'resync':
        // Первое подключение после запуска: экраны только что всё загрузили.
        // Переподключение: пока связи не было, события могли потеряться.
        if (name == 'ready' && !_sawFirstReady) {
          _sawFirstReady = true;
          return;
        }
        unawaited(_remote.refreshAfterRemoteChange().catchError((_) {}));
        _accountChanges.add(null);
    }
  }
}
