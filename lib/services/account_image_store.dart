import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:pool/pool.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'image_utils.dart';
import 'remote_backend_service.dart';

/// Фоны задач и событий хранятся на сервере отдельно от снимка аккаунта:
/// снимок ссылается на них по хэшу, и каждая картинка загружается и
/// скачивается один раз.
///
/// Сервер хранит уменьшенную копию под другим хэшем, поэтому здесь
/// запоминается, какой локальный файл (по SHA-256 содержимого) какой
/// серверной картинке соответствует.
class AccountImageStore {
  /// [imagesDirectory] — для тестов; по умолчанию файлы лежат там же, где
  /// остальные картинки приложения.
  AccountImageStore(this._remote, {Directory? imagesDirectory})
    : _imagesDirectory = imagesDirectory;

  final RemoteBackendService _remote;
  final Directory? _imagesDirectory;
  static const String _refsPrefix = 'account_image_refs_v1_';

  /// Не больше четырёх загрузок или скачиваний одновременно.
  final Pool _transfers = Pool(4);

  /// Серверные хэши для локальных файлов [paths]. Картинки, которых на
  /// сервере ещё нет, загружаются. Файл, который не читается, —
  /// [StateError], как и раньше при сборке снимка.
  Future<Map<String, String>> refsFor(
    String scope,
    Iterable<String> paths,
  ) async {
    final hashOfPath = <String, String>{};
    for (final path in paths.toSet()) {
      final hash = await ImageUtils.contentHash(path);
      if (hash == null) {
        throw StateError('Unable to read a referenced local image.');
      }
      hashOfPath[path] = hash;
    }

    final known = await _load(scope);
    final pathOfHash = {
      for (final entry in hashOfPath.entries) entry.value: entry.key,
    };
    final unknown = pathOfHash.keys.where((hash) => !known.containsKey(hash));
    if (unknown.isNotEmpty) {
      known.addAll(await _remote.resolveAccountImages(unknown));
      final missing = pathOfHash.keys.where((hash) => !known.containsKey(hash));
      await Future.wait(
        missing.map(
          (hash) => _transfers.withResource(() async {
            final bytes = await File(pathOfHash[hash]!).readAsBytes();
            known[hash] = await _remote.uploadAccountImage(bytes);
          }),
        ),
      );
    }

    // Хранятся только соответствия файлов текущего снимка: остальные при
    // необходимости снова узнаются одним запросом.
    await _save(scope, {
      for (final hash in pathOfHash.keys) hash: known[hash]!,
    });
    return {
      for (final entry in hashOfPath.entries) entry.key: known[entry.value]!,
    };
  }

  /// Локальные файлы для картинок снимка; недостающие скачиваются.
  /// Картинки, которых нет и на сервере, в ответ не попадают.
  Future<Map<String, String>> pathsFor(
    String scope,
    Iterable<String> hashes,
  ) async {
    final paths = <String, String>{};
    await Future.wait(
      hashes.toSet().map((hash) async {
        var path = await ImageUtils.managedImageForHash(
          hash,
          targetDirectory: _imagesDirectory,
        );
        path ??= await _transfers.withResource(() async {
          final bytes = await _remote.downloadAccountImage(hash);
          if (bytes == null || sha256.convert(bytes).toString() != hash) {
            return null;
          }
          return ImageUtils.saveImageBytes(
            bytes,
            prefix: 'account_image',
            targetDirectory: _imagesDirectory,
          );
        });
        if (path != null) {
          paths[hash] = path;
        }
      }),
    );

    final known = await _load(scope);
    for (final hash in paths.keys) {
      known[hash] = hash;
    }
    await _save(scope, known);
    return paths;
  }

  /// Сервер не нашёл эти картинки: в следующий раз они загрузятся заново.
  Future<void> forget(String scope, Iterable<String> serverHashes) async {
    final gone = serverHashes.toSet();
    final known = await _load(scope);
    known.removeWhere((_, serverHash) => gone.contains(serverHash));
    await _save(scope, known);
  }

  Future<void> clear(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_refsPrefix$scope');
  }

  Future<Map<String, String>> _load(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_refsPrefix$scope');
    if (raw == null || raw.isEmpty) {
      return <String, String>{};
    }
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map
          ? {
              for (final entry in decoded.entries)
                if (entry.key is String && entry.value is String)
                  entry.key as String: entry.value as String,
            }
          : <String, String>{};
    } catch (_) {
      return <String, String>{};
    }
  }

  Future<void> _save(String scope, Map<String, String> refs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_refsPrefix$scope', jsonEncode(refs));
  }
}
