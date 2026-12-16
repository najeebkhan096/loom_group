import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A photo in a product draft: one already stored, or one just picked from
/// the admin's device and not uploaded yet.
sealed class DraftImage extends Equatable {
  const DraftImage();
}

/// A photo the store already serves, by URL.
final class StoredImage extends DraftImage {
  const StoredImage(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

/// Why a picked photo can't be uploaded.
enum PickedImageProblem { tooLarge, unsupportedType }

/// A photo picked from the device, held in memory until the product is
/// saved.
///
/// [id] is unique per pick. Equality uses it alone, so comparing drafts
/// never compares megabytes of pixels.
final class PickedImage extends DraftImage {
  const PickedImage({
    required this.id,
    required this.bytes,
    required this.fileName,
    required this.contentType,
  });

  /// Largest photo accepted, after the picker's own downscaling. Mirrors the
  /// storage security rules.
  static const int maxBytes = 5 * 1024 * 1024;

  /// Formats every browser and phone can show.
  static const Set<String> supportedTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  final String id;
  final Uint8List bytes;
  final String fileName;

  /// MIME type, for example `image/jpeg`.
  final String contentType;

  int get sizeInBytes => bytes.lengthInBytes;

  /// File extension matching [contentType], used to name the upload.
  String get extension => switch (contentType) {
    'image/png' => 'png',
    'image/webp' => 'webp',
    _ => 'jpg',
  };

  PickedImageProblem? get problem {
    if (!supportedTypes.contains(contentType)) {
      return PickedImageProblem.unsupportedType;
    }
    if (sizeInBytes > maxBytes) return PickedImageProblem.tooLarge;
    return null;
  }

  /// The MIME type of a file named [fileName], from its extension, for
  /// platforms that don't report one. Empty when unknown.
  static String contentTypeOf(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final extension = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      'heic' => 'image/heic',
      _ => '',
    };
  }

  @override
  List<Object?> get props => [id];
}
