import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileData {
  const ProfileData({
    required this.name,
    required this.backgroundColorValue,
    this.avatarPath,
    this.avatarBase64,
    this.updatedAt,
  });

  final String name;
  final int backgroundColorValue;
  final String? avatarPath;
  final String? avatarBase64;
  final DateTime? updatedAt;

  Color get backgroundColor => Color(backgroundColorValue);
}

class ProfileService {
  static const String _nameKey = 'profile_name';
  static const String _avatarPathKey = 'profile_avatar_path';
  static const String _avatarBase64Key = 'profile_avatar_base64';
  static const String _backgroundColorKey = 'profile_background_color';
  static const String _updatedAtKey = 'profile_updated_at';
  static const int _defaultBackgroundColor = 0xFFE9E1F6;
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static Future<ProfileData> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return ProfileData(
      name: (prefs.getString(_nameKey) ?? '').trim(),
      avatarPath: prefs.getString(_avatarPathKey),
      avatarBase64: prefs.getString(_avatarBase64Key),
      backgroundColorValue:
          prefs.getInt(_backgroundColorKey) ?? _defaultBackgroundColor,
      updatedAt: DateTime.tryParse(prefs.getString(_updatedAtKey) ?? ''),
    );
  }

  static Future<bool> hasName() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_nameKey) ?? '').trim().isNotEmpty;
  }

  static Future<void> saveName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name.trim());
    await _markUpdated(prefs);
  }

  static Future<void> saveAvatarPath(String? avatarPath) async {
    final prefs = await SharedPreferences.getInstance();
    if (avatarPath == null || avatarPath.trim().isEmpty) {
      await prefs.remove(_avatarPathKey);
    } else {
      await prefs.setString(_avatarPathKey, avatarPath.trim());
    }
    await prefs.remove(_avatarBase64Key);
    await _markUpdated(prefs);
  }

  static Future<void> saveAvatarBase64(String? avatarBase64) async {
    final prefs = await SharedPreferences.getInstance();
    if (avatarBase64 == null || avatarBase64.trim().isEmpty) {
      await prefs.remove(_avatarBase64Key);
    } else {
      await prefs.setString(_avatarBase64Key, avatarBase64.trim());
    }
    await _markUpdated(prefs);
  }

  static Future<void> saveBackgroundColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_backgroundColorKey, color.toARGB32());
    await _markUpdated(prefs);
  }

  static Future<void> saveProfileSnapshot({
    required String name,
    required int backgroundColorValue,
    String? avatarPath,
    String? avatarBase64,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name.trim());
    await prefs.setInt(_backgroundColorKey, backgroundColorValue);

    if (avatarPath == null || avatarPath.trim().isEmpty) {
      await prefs.remove(_avatarPathKey);
    } else {
      await prefs.setString(_avatarPathKey, avatarPath.trim());
    }

    if (avatarPath?.trim().isNotEmpty == true ||
        avatarBase64 == null ||
        avatarBase64.trim().isEmpty) {
      await prefs.remove(_avatarBase64Key);
    } else {
      await prefs.setString(_avatarBase64Key, avatarBase64.trim());
    }

    await _markUpdated(prefs);
  }

  static Future<bool> clearRedundantAvatarBase64() async {
    final prefs = await SharedPreferences.getInstance();
    final avatarPath = prefs.getString(_avatarPathKey)?.trim() ?? '';
    final avatarBase64 = prefs.getString(_avatarBase64Key)?.trim() ?? '';
    if (avatarPath.isEmpty || avatarBase64.isEmpty) {
      return false;
    }

    try {
      final avatarFile = File(avatarPath);
      if (!await avatarFile.exists() || await avatarFile.length() == 0) {
        return false;
      }
      return prefs.remove(_avatarBase64Key);
    } catch (_) {
      return false;
    }
  }

  static Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_nameKey);
    await prefs.remove(_avatarPathKey);
    await prefs.remove(_avatarBase64Key);
    await prefs.remove(_backgroundColorKey);
    await prefs.remove(_updatedAtKey);
    _markChanged();
  }

  static Future<void> _markUpdated(SharedPreferences prefs) async {
    await prefs.setString(_updatedAtKey, DateTime.now().toIso8601String());
    _markChanged();
  }

  static void _markChanged() {
    revision.value = revision.value + 1;
  }
}
