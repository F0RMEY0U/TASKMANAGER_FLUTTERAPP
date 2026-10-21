import 'dart:convert';

import 'package:crypto/crypto.dart';

typedef AccountItems = List<Map<String, dynamic>>;

/// Личные задачи и события одного снимка аккаунта.
class AccountSnapshot {
  const AccountSnapshot({required this.tasks, required this.events});

  final AccountItems tasks;
  final AccountItems events;
}

/// Как выглядел каждый элемент в момент последней синхронизации: отдельно
/// у себя на устройстве и на сервере. Это разные отпечатки, потому что
/// приложение при сохранении может дописать поля по умолчанию.
class SyncedFingerprint {
  const SyncedFingerprint({required this.local, required this.remote});

  final String local;
  final String remote;
}

class AccountStateBase {
  const AccountStateBase({
    this.tasks = const <String, SyncedFingerprint>{},
    this.events = const <String, SyncedFingerprint>{},
  });

  /// Снимок после синхронизации: [local] — как данные выглядят на
  /// устройстве, [remote] — как их вернул сервер.
  factory AccountStateBase.of({
    required AccountSnapshot local,
    required AccountSnapshot remote,
  }) {
    Map<String, SyncedFingerprint> combine(
      AccountItems localItems,
      AccountItems remoteItems,
    ) {
      final localFingerprints = AccountStateMerger.fingerprints(localItems);
      final remoteFingerprints = AccountStateMerger.fingerprints(remoteItems);
      return {
        for (final key in {
          ...localFingerprints.keys,
          ...remoteFingerprints.keys,
        })
          key: SyncedFingerprint(
            local: localFingerprints[key] ?? '',
            remote: remoteFingerprints[key] ?? '',
          ),
      };
    }

    return AccountStateBase(
      tasks: combine(local.tasks, remote.tasks),
      events: combine(local.events, remote.events),
    );
  }

  factory AccountStateBase.fromJson(Map<String, dynamic> json) {
    Map<String, SyncedFingerprint> read(dynamic value) {
      final result = <String, SyncedFingerprint>{};
      if (value is Map) {
        value.forEach((key, pair) {
          if (pair is List && pair.length == 2) {
            result['$key'] = SyncedFingerprint(
              local: '${pair[0]}',
              remote: '${pair[1]}',
            );
          }
        });
      }
      return result;
    }

    return AccountStateBase(
      tasks: read(json['tasks']),
      events: read(json['events']),
    );
  }

  final Map<String, SyncedFingerprint> tasks;
  final Map<String, SyncedFingerprint> events;

  Map<String, dynamic> toJson() {
    Map<String, List<String>> write(Map<String, SyncedFingerprint> values) => {
      for (final entry in values.entries)
        entry.key: [entry.value.local, entry.value.remote],
    };

    return {'tasks': write(tasks), 'events': write(events)};
  }
}

/// Трёхстороннее слияние личных данных, когда другое устройство успело
/// сохранить свои изменения. Элементы сравниваются по `id` с состоянием
/// последней синхронизации:
/// - изменили только здесь — остаётся здешняя версия;
/// - изменили только там — берётся серверная;
/// - изменили и там, и здесь — побеждает это устройство;
/// - новое с любой стороны сохраняется;
/// - удалённое на одной стороне удаляется, если другая его не меняла.
class AccountStateMerger {
  const AccountStateMerger._();

  static AccountSnapshot merge({
    required AccountSnapshot local,
    required AccountSnapshot remote,
    required AccountStateBase base,
  }) {
    return AccountSnapshot(
      tasks: mergeItems(
        local: local.tasks,
        remote: remote.tasks,
        base: base.tasks,
      ),
      events: mergeItems(
        local: local.events,
        remote: remote.events,
        base: base.events,
      ),
    );
  }

  static AccountItems mergeItems({
    required AccountItems local,
    required AccountItems remote,
    required Map<String, SyncedFingerprint> base,
  }) {
    final remoteByKey = {for (final item in remote) keyOf(item): item};
    final localKeys = <String>{};
    final merged = <Map<String, dynamic>>[];

    for (final item in local) {
      final key = keyOf(item);
      localKeys.add(key);
      final synced = base[key];
      final unchangedHere = synced != null && fingerprint(item) == synced.local;
      final remoteItem = remoteByKey[key];

      if (remoteItem != null) {
        merged.add(unchangedHere ? remoteItem : item);
      } else if (synced == null || !unchangedHere) {
        // Новое здесь или изменено здесь после удаления там: не теряем.
        merged.add(item);
      }
    }

    for (final item in remote) {
      final key = keyOf(item);
      if (localKeys.contains(key)) {
        continue;
      }
      final synced = base[key];
      final unchangedThere =
          synced != null && fingerprint(item) == synced.remote;
      if (!unchangedThere) {
        merged.add(item);
      }
    }

    return merged;
  }

  static bool sameItems(AccountItems left, AccountItems right) {
    if (left.length != right.length) {
      return false;
    }
    for (var index = 0; index < left.length; index++) {
      if (fingerprint(left[index]) != fingerprint(right[index])) {
        return false;
      }
    }
    return true;
  }

  static Map<String, String> fingerprints(AccountItems items) {
    return {for (final item in items) keyOf(item): fingerprint(item)};
  }

  static String keyOf(Map<String, dynamic> item) {
    final id = item['id'];
    return id is String && id.isNotEmpty ? id : '#${fingerprint(item)}';
  }

  /// Отпечаток не зависит от порядка ключей: сервер хранит JSON в jsonb,
  /// а jsonb переставляет ключи.
  static String fingerprint(Map<String, dynamic> item) {
    return sha1.convert(utf8.encode(jsonEncode(_canonical(item)))).toString();
  }

  static Object? _canonical(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => '$key').toList()..sort();
      return {for (final key in keys) key: _canonical(value[key])};
    }
    if (value is List) {
      return value.map(_canonical).toList();
    }
    return value;
  }
}
