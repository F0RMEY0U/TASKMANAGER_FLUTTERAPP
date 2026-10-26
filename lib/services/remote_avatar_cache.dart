import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

/// Кэш аватаров чужих профилей. Картинки лежат файлами в папке кэша
/// приложения, а не Base64-строками в настройках: настройки на iOS — один
/// plist, который целиком читается в память при каждом запуске.
///
/// Имя файла — хэши id профиля и версии аватара, поэтому новая версия
/// картинки просто заменяет старую.
class RemoteAvatarCache {
  RemoteAvatarCache({Future<Directory> Function()? directoryProvider})
    : _directoryProvider = directoryProvider ?? _defaultDirectory;

  static const String _directoryName = 'remote_avatars_v1';

  /// Аватары, которые не открывались дольше этого срока, удаляются.
  static const Duration staleAfter = Duration(days: 30);

  final Future<Directory> Function() _directoryProvider;
  Future<Directory?>? _directory;
  int _temporaryFileCounter = 0;

  static Future<Directory> _defaultDirectory() async {
    final base = await getApplicationCacheDirectory();
    return Directory(_join(base.path, _directoryName));
  }

  /// `null`, если папка недоступна (например, в тестах без плагинов):
  /// тогда аватары просто не кэшируются и скачиваются заново.
  Future<Directory?> _resolveDirectory() {
    return _directory ??= () async {
      try {
        final directory = await _directoryProvider();
        if (!await directory.exists()) {
          await directory.create(recursive: true);
        }
        return directory;
      } catch (_) {
        return null;
      }
    }();
  }

  Future<String?> read(String profileId, String hash) async {
    final directory = await _resolveDirectory();
    if (directory == null) {
      return null;
    }

    final file = File(_join(directory.path, _fileName(profileId, hash)));
    try {
      if (!await file.exists()) {
        return null;
      }
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        return null;
      }
      // Отметка последнего использования: по ней чистятся давно не нужные.
      try {
        await file.setLastModified(DateTime.now());
      } catch (_) {}
      return base64Encode(bytes);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String profileId, String hash, String base64Data) async {
    final directory = await _resolveDirectory();
    if (directory == null) {
      return;
    }

    final List<int> bytes;
    try {
      bytes = base64Decode(_payload(base64Data));
    } catch (_) {
      return;
    }
    if (bytes.isEmpty) {
      return;
    }

    final name = _fileName(profileId, hash);
    final destination = File(_join(directory.path, name));
    if (!await destination.exists()) {
      _temporaryFileCounter++;
      final temporary = File(
        _join(
          directory.path,
          '.$name.${DateTime.now().microsecondsSinceEpoch}_$_temporaryFileCounter.tmp',
        ),
      );
      try {
        await temporary.writeAsBytes(bytes, flush: true);
        await temporary.rename(destination.path);
      } catch (_) {
        return;
      } finally {
        await _deleteIfExists(temporary);
      }
    }

    final profilePrefix = '${_profileKey(profileId)}_';
    await _deleteWhere(
      directory,
      (fileName) => fileName != name && fileName.startsWith(profilePrefix),
    );
  }

  /// Удаляет все версии аватаров этих профилей.
  Future<void> remove(Iterable<String> profileIds) async {
    final prefixes = {for (final id in profileIds) '${_profileKey(id)}_'};
    if (prefixes.isEmpty) {
      return;
    }
    final directory = await _resolveDirectory();
    if (directory == null) {
      return;
    }
    await _deleteWhere(
      directory,
      (fileName) => prefixes.any(fileName.startsWith),
    );
  }

  /// Удаляет аватары, которые не открывались дольше [staleAfter], и
  /// недописанные временные файлы.
  Future<void> pruneStale({DateTime? now}) async {
    final directory = await _resolveDirectory();
    if (directory == null) {
      return;
    }
    final threshold = (now ?? DateTime.now()).subtract(staleAfter);
    try {
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is! File) {
          continue;
        }
        try {
          if ((await entity.lastModified()).isBefore(threshold)) {
            await entity.delete();
          }
        } catch (_) {}
      }
    } catch (_) {}
  }

  Future<void> clear() async {
    final directory = await _resolveDirectory();
    _directory = null;
    if (directory == null) {
      return;
    }
    try {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } catch (_) {}
  }

  static String _profileKey(String profileId) =>
      sha1.convert(utf8.encode(profileId)).toString().substring(0, 20);

  static String _fileName(String profileId, String hash) =>
      '${_profileKey(profileId)}_'
      '${sha1.convert(utf8.encode(hash)).toString().substring(0, 20)}.img';

  static String _payload(String raw) {
    final value = raw.trim();
    if (!value.startsWith('data:')) {
      return value;
    }
    final comma = value.indexOf(',');
    return comma < 0 ? '' : value.substring(comma + 1);
  }

  static Future<void> _deleteWhere(
    Directory directory,
    bool Function(String fileName) test,
  ) async {
    try {
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is File && test(_baseName(entity.path))) {
          await _deleteIfExists(entity);
        }
      }
    } catch (_) {}
  }

  static String _baseName(String path) =>
      path.replaceAll('\\', '/').split('/').last;

  static String _join(String parent, String child) =>
      '$parent${Platform.pathSeparator}$child';

  static Future<void> _deleteIfExists(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
