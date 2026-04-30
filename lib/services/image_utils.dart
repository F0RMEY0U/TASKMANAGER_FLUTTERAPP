import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';


class ImageUtils {
  static Future<String?> pickAndResizeImage({
    required BuildContext context,
    int maxWidth = 1024,
    int quality = 88,
  }) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return null;


      final inputFile = File(pickedFile.path);


      final dir = await getApplicationDocumentsDirectory();
      final targetPath = '${dir.path}/img_${DateTime.now().millisecondsSinceEpoch}.jpg';


      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        inputFile.absolute.path,
        targetPath,
        quality: quality,
        minWidth: maxWidth,
      );


      return compressedFile?.path ?? inputFile.path;
    } catch (e, st) {
      if (kDebugMode) {
        print('ImageUtils.pickAndResizeImage error: $e');
        print(st);
      }
      return null;
    }
  }


  static Future<void> precacheFileImage(BuildContext context, String? path, {int targetWidth = 800}) async {
    try {
      if (path == null || path.isEmpty) return;
      final file = File(path);
      if (!file.existsSync()) return;
      final provider = ResizeImage(FileImage(file), width: targetWidth);
      await precacheImage(provider, context);
    } catch (e) {
      if (kDebugMode) print('precacheFileImage error: $e');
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
      if (kDebugMode) print('fileProvider fallback due to error: $e');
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
      if (!await file.exists()) {
        return null;
      }
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        return null;
      }
      return base64Encode(bytes);
    } catch (e) {
      if (kDebugMode) print('encodeFileToBase64 error: $e');
      return null;
    }
  }

  static Future<String?> saveBase64Image(
    String? base64Data, {
    String prefix = 'img_sync',
  }) async {
    try {
      if (base64Data == null || base64Data.trim().isEmpty) {
        return null;
      }

      final bytes = base64Decode(base64Data.trim());
      if (bytes.isEmpty) {
        return null;
      }

      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/${prefix}_${DateTime.now().microsecondsSinceEpoch}.jpg';
      final file = File(path);
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (e) {
      if (kDebugMode) print('saveBase64Image error: $e');
      return null;
    }
  }
}
