import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';

import '../services/remote_backend_service.dart';

/// Картинка аватара чужого профиля для `CircleAvatar.foregroundImage`.
///
/// Если Base64 уже есть (свой профиль), картинка берётся из него без сети.
/// Иначе она загружается по адресу с версией аватара и хранится в дисковом
/// кэше `cached_network_image`: адрес с хэшем никогда не меняет содержимое,
/// поэтому повторно картинка не скачивается. Если загрузить не удалось,
/// `CircleAvatar` показывает свой `child` (инициал).
ImageProvider? remoteAvatarImage(RemoteProfile? profile) {
  if (profile == null) {
    return null;
  }

  final inline = profile.avatarBase64?.trim();
  if (inline != null && inline.isNotEmpty) {
    try {
      return MemoryImage(base64Decode(inline));
    } catch (_) {
      // Битые данные: попробуем адрес ниже.
    }
  }

  final hash = profile.avatarHash;
  if (hash == null || hash.isEmpty) {
    return null;
  }
  return CachedNetworkImageProvider(
    RemoteBackendService.instance.avatarUrl(profile.id, hash),
  );
}
