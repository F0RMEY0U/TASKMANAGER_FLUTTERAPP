import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ImageCleanupResult {
  const ImageCleanupResult({
    required this.deletedFiles,
    required this.deletedBytes,
    required this.failedFiles,
  });

  const ImageCleanupResult.empty()
    : deletedFiles = 0,
      deletedBytes = 0,
      failedFiles = 0;

  final int deletedFiles;
  final int deletedBytes;
  final int failedFiles;
}

class ImageUtils {
  static const String _managedDirectoryName = 'managed_images_v1';
  static final RegExp _managedImageName = RegExp(r'^[0-9a-f]{64}\.img$');
  static final RegExp _managedTemporaryName = RegExp(
    r'^\.[0-9a-f]{64}\.[0-9_]+\.tmp$',
  );
  static final RegExp _legacyImageName = RegExp(
    r'^(?:img|img_sync|profile_avatar|task_bg|task_bg_override|event_bg|event_bg_override)_[0-9]+\.(?:jpg|jpeg)$',
    caseSensitive: false,
  );
  static int _temporaryFileCounter = 0;

  static Future<String?> pickAndResizeImage({
    required BuildContext context,
    int maxWidth = 1024,
    int quality = 82,
  }) async {
    try {
      final picker = ImagePicker();
      final boundedWidth = maxWidth.clamp(320, 2048).toInt();
      final boundedQuality = quality.clamp(55, 95).toInt();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: boundedWidth.toDouble(),
        maxHeight: boundedWidth.toDouble(),
        imageQuality: 100,
        requestFullMetadata: false,
      );
      if (pickedFile == null) {
        return null;
      }

      final compressedBytes = await FlutterImageCompress.compressWithFile(
        pickedFile.path,
        minWidth: boundedWidth,
        minHeight: boundedWidth,
        quality: boundedQuality,
        autoCorrectionAngle: true,
        format: CompressFormat.jpeg,
        keepExif: false,
      );
      if (compressedBytes != null && compressedBytes.isNotEmpty) {
        return _saveManagedBytes(compressedBytes, prefix: 'picked');
      }

      return adoptImageFile(pickedFile.path);
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('ImageUtils.pickAndResizeImage error: $e');
        debugPrintStack(stackTrace: st);
      }
      return null;
    }
  }

  static Future<void> precacheFileImage(
    BuildContext context,
    String? path, {
    int targetWidth = 800,
  }) async {
    try {
      if (path == null || path.isEmpty) return;
      final file = File(path);
      if (!file.existsSync()) return;
      final provider = ResizeImage(FileImage(file), width: targetWidth);
      await precacheImage(provider, context);
    } catch (e) {
      if (kDebugMode) debugPrint('precacheFileImage error: $e');
    }
  }

  static ImageProvider fileProvider(String? path, {int targetWidth = 800}) {
    try {
      if (path == null || path.isEmpty) {
        return const AssetImage('icon/icon.png');
      }
      final file = File(path);
      if (!file.existsSync()) {
        return const AssetImage('icon/icon.png');
      }
      return ResizeImage(FileImage(file), width: targetWidth);
    } catch (e) {
      if (kDebugMode) debugPrint('fileProvider fallback due to error: $e');
      return const AssetImage('icon/icon.png');
    }
  }

  static void clearImageCache() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  static Future<String?> encodeFileToBase64(String? path) async {
    try {
      if (path == null || path.isEmpty) {
        return null;
      }
      final file = File(path);
      if (!await file.exists() || await file.length() == 0) {
        return null;
      }

      final buffer = StringBuffer();
      await for (final chunk in file.openRead().transform(base64.encoder)) {
        buffer.write(chunk);
      }
      return buffer.length == 0 ? null : buffer.toString();
    } catch (e) {
      if (kDebugMode) debugPrint('encodeFileToBase64 error: $e');
      return null;
    }
  }

  static Future<String?> saveBase64Image(
    String? base64Data, {
    String prefix = 'img_sync',
    Directory? targetDirectory,
  }) async {
    try {
      final payload = _base64Payload(base64Data);
      if (payload == null) {
        return null;
      }

      final bytes = base64Decode(payload);
      if (bytes.isEmpty) {
        return null;
      }

      return _saveManagedBytes(
        bytes,
        prefix: prefix,
        targetDirectory: targetDirectory,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('saveBase64Image error: $e');
      return null;
    }
  }

  /// Сохраняет байты картинки (например, скачанные с сервера) как файл
  /// `<sha256>.img`; такой же файл уже на месте — возвращается он.
  static Future<String?> saveImageBytes(
    Uint8List bytes, {
    String prefix = 'img_sync',
    Directory? targetDirectory,
  }) async {
    try {
      return await _saveManagedBytes(
        bytes,
        prefix: prefix,
        targetDirectory: targetDirectory,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('saveImageBytes error: $e');
      return null;
    }
  }

  /// Готовый файл с таким SHA-256 содержимого, если он уже есть.
  static Future<String?> managedImageForHash(
    String hash, {
    Directory? targetDirectory,
  }) async {
    if (!_managedImageName.hasMatch('$hash.img')) {
      return null;
    }
    final directory = await _resolveManagedDirectory(targetDirectory);
    final file = File(_join(directory.path, '$hash.img'));
    return await file.exists() ? file.path : null;
  }

  /// SHA-256 содержимого файла. Управляемые файлы названы по нему, поэтому
  /// читать их не нужно.
  static Future<String?> contentHash(String? path) async {
    try {
      final trimmedPath = path?.trim() ?? '';
      if (trimmedPath.isEmpty) {
        return null;
      }
      final file = File(trimmedPath);
      if (!await file.exists() || await file.length() == 0) {
        return null;
      }
      final name = _fileName(trimmedPath);
      if (_managedImageName.hasMatch(name)) {
        return name.substring(0, 64);
      }
      return (await sha256.bind(file.openRead()).first).toString();
    } catch (e) {
      if (kDebugMode) debugPrint('contentHash error: $e');
      return null;
    }
  }

  static Future<String?> adoptImageFile(
    String? sourcePath, {
    Directory? targetDirectory,
  }) async {
    try {
      final trimmedPath = sourcePath?.trim() ?? '';
      if (trimmedPath.isEmpty) {
        return null;
      }

      final source = File(trimmedPath);
      if (!await source.exists() || await source.length() == 0) {
        return null;
      }

      final digest = (await sha256.bind(source.openRead()).first).toString();
      final directory = await _resolveManagedDirectory(targetDirectory);
      final destination = File(_join(directory.path, '$digest.img'));
      if (await destination.exists()) {
        return destination.path;
      }

      final temporary = File(
        _join(directory.path, '.$digest.${_nextTemporarySuffix()}.tmp'),
      );
      try {
        await source.copy(temporary.path);
        return await _commitTemporaryFile(temporary, destination);
      } finally {
        await _deleteIfExists(temporary);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('adoptImageFile error: $e');
      return null;
    }
  }

  static Future<bool> isOwnedImagePath(
    String? imagePath, {
    Directory? documentsDirectory,
  }) async {
    final path = imagePath?.trim() ?? '';
    if (path.isEmpty) {
      return false;
    }

    final documents =
        documentsDirectory ?? await getApplicationDocumentsDirectory();
    final file = File(path);
    final parentPath = _pathKey(file.parent.path);
    final fileName = _fileName(file.path);
    if (parentPath == _pathKey(documents.path)) {
      return _legacyImageName.hasMatch(fileName);
    }

    final managedDirectory = Directory(
      _join(documents.path, _managedDirectoryName),
    );
    return parentPath == _pathKey(managedDirectory.path) &&
        _managedImageName.hasMatch(fileName);
  }

  static Future<ImageCleanupResult> cleanupOrphanedImages({
    required Iterable<String?> referencedPaths,
    Duration minimumAge = const Duration(hours: 24),
    Directory? documentsDirectory,
  }) async {
    final references = referencedPaths
        .whereType<String>()
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .map(_pathKey)
        .toSet();
    final documents =
        documentsDirectory ?? await getApplicationDocumentsDirectory();
    final managedDirectory = Directory(
      _join(documents.path, _managedDirectoryName),
    );

    var deletedFiles = 0;
    var deletedBytes = 0;
    var failedFiles = 0;

    Future<void> deleteCandidate(File file, {required Duration minAge}) async {
      if (references.contains(_pathKey(file.path))) {
        return;
      }

      try {
        final stat = await file.stat();
        if (minAge > Duration.zero &&
            DateTime.now().difference(stat.modified).compareTo(minAge) < 0) {
          return;
        }
        final length = stat.size;
        await file.delete();
        deletedFiles++;
        deletedBytes += length;
      } catch (_) {
        failedFiles++;
      }
    }

    if (await managedDirectory.exists()) {
      try {
        await for (final entity in managedDirectory.list(followLinks: false)) {
          final type = await FileSystemEntity.type(
            entity.path,
            followLinks: false,
          );
          if (type != FileSystemEntityType.file) {
            continue;
          }
          final name = _fileName(entity.path);
          if (!_managedImageName.hasMatch(name) &&
              !_managedTemporaryName.hasMatch(name)) {
            continue;
          }
          await deleteCandidate(File(entity.path), minAge: minimumAge);
        }
      } catch (_) {
        failedFiles++;
      }
    }

    try {
      await for (final entity in documents.list(followLinks: false)) {
        final type = await FileSystemEntity.type(
          entity.path,
          followLinks: false,
        );
        if (type != FileSystemEntityType.file ||
            !_legacyImageName.hasMatch(_fileName(entity.path))) {
          continue;
        }
        await deleteCandidate(File(entity.path), minAge: Duration.zero);
      }
    } catch (_) {
      failedFiles++;
    }

    return ImageCleanupResult(
      deletedFiles: deletedFiles,
      deletedBytes: deletedBytes,
      failedFiles: failedFiles,
    );
  }

  static Future<String?> _saveManagedBytes(
    Uint8List bytes, {
    required String prefix,
    Directory? targetDirectory,
  }) async {
    if (bytes.isEmpty) {
      return null;
    }

    final digest = sha256.convert(bytes).toString();
    final directory = await _resolveManagedDirectory(targetDirectory);
    final destination = File(_join(directory.path, '$digest.img'));
    if (await destination.exists()) {
      return destination.path;
    }

    final safePrefix = prefix.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final temporary = File(
      _join(
        directory.path,
        '.$digest.${_nextTemporarySuffix()}_${safePrefix.hashCode.abs()}.tmp',
      ),
    );
    try {
      await temporary.writeAsBytes(bytes, flush: true);
      return await _commitTemporaryFile(temporary, destination);
    } finally {
      await _deleteIfExists(temporary);
    }
  }

  static Future<String> _commitTemporaryFile(
    File temporary,
    File destination,
  ) async {
    if (await destination.exists()) {
      return destination.path;
    }
    try {
      final committed = await temporary.rename(destination.path);
      return committed.path;
    } on FileSystemException {
      if (await destination.exists()) {
        return destination.path;
      }
      rethrow;
    }
  }

  static Future<Directory> _resolveManagedDirectory(
    Directory? targetDirectory,
  ) async {
    final directory =
        targetDirectory ??
        Directory(
          _join(
            (await getApplicationDocumentsDirectory()).path,
            _managedDirectoryName,
          ),
        );
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  static String? _base64Payload(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) {
      return null;
    }
    if (!value.startsWith('data:')) {
      return value;
    }
    final comma = value.indexOf(',');
    return comma < 0 || comma == value.length - 1
        ? null
        : value.substring(comma + 1);
  }

  static String _nextTemporarySuffix() {
    _temporaryFileCounter++;
    return '${DateTime.now().microsecondsSinceEpoch}_$_temporaryFileCounter';
  }

  static String _pathKey(String path) {
    final normalized = File(
      path,
    ).absolute.path.replaceAll(RegExp(r'[\\/]+'), Platform.pathSeparator);
    return Platform.isWindows ? normalized.toLowerCase() : normalized;
  }

  static String _fileName(String path) =>
      path.replaceAll('\\', '/').split('/').last;

  static String _join(String parent, String child) =>
      '$parent${Platform.pathSeparator}$child';

  static Future<void> _deleteIfExists(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
    }
  }
}
