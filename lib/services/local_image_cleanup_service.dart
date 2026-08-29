import 'package:flutter/foundation.dart';

import '../classes/events/eventmanager.dart';
import '../classes/tasks/taskmanager.dart';
import 'image_utils.dart';
import 'profile_service.dart';

class LocalImageCleanupService {
  LocalImageCleanupService._();

  static Future<void> _cleanupTail = Future<void>.value();

  static Future<ImageCleanupResult> cleanupOrphanedImages({
    Duration minimumAge = const Duration(hours: 24),
  }) {
    final cleanup = _cleanupTail.then(
      (_) => _runCleanup(minimumAge: minimumAge),
    );
    _cleanupTail = cleanup.then<void>((_) {});
    return cleanup;
  }

  static Future<ImageCleanupResult> _runCleanup({
    required Duration minimumAge,
  }) async {
    try {
      final profile = await ProfileService.loadProfile();
      final referencedPaths = <String?>[profile.avatarPath];

      for (final task in TaskManager().getStoredTasks()) {
        referencedPaths.add(task.backgroundImagePath);
        referencedPaths.addAll(task.backgroundImageOverrides.values);
      }
      for (final event in EventManager().getStoredEvents()) {
        referencedPaths.add(event.backgroundImagePath);
        referencedPaths.addAll(event.backgroundImageOverrides.values);
      }

      ImageUtils.clearImageCache();
      return await ImageUtils.cleanupOrphanedImages(
        referencedPaths: referencedPaths,
        minimumAge: minimumAge,
      );
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('Local image cleanup failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
      return const ImageCleanupResult(
        deletedFiles: 0,
        deletedBytes: 0,
        failedFiles: 1,
      );
    }
  }
}
