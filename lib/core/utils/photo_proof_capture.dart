import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Raised when a photo could not be prepared for upload.
class PhotoProofException implements Exception {
  final String message;

  const PhotoProofException(this.message);

  @override
  String toString() => message;
}

/// Captures and encodes a task proof photo.
///
/// Camera is tried first; if it is unavailable (or the child cancels), the
/// library is offered as a fallback. The returned value is a base64 data URL
/// accepted by the backend's `proofUrl` field. Returns `null` when the child
/// cancels so callers can abort the completion instead of submitting a task
/// without its required proof.
class PhotoProofCapture {
  PhotoProofCapture._();

  static const int maxBytes = 8 * 1024 * 1024;
  static const int maxWidth = 1280;
  static const int imageQuality = 60;

  static final ImagePicker _picker = ImagePicker();

  /// Picks one photo from [source] and returns it as a base64 data URL.
  ///
  /// Returns `null` when the child cancels the picker. Throws
  /// [PhotoProofException] with a child-friendly message when the source
  /// cannot be opened or the photo cannot be used.
  static Future<String?> pickFromSource(ImageSource source) async {
    XFile? image;
    try {
      image = await _picker.pickImage(
        source: source,
        maxWidth: maxWidth.toDouble(),
        imageQuality: imageQuality,
        preferredCameraDevice: CameraDevice.rear,
      );
    } on PlatformException catch (error) {
      throw PhotoProofException(
        source == ImageSource.camera
            ? 'Could not open the camera: ${error.message ?? error.code}'
            : 'Could not open the photo library: ${error.message ?? error.code}',
      );
    }
    if (image == null) return null;
    return _toDataUrl(image);
  }

  static Future<String?> capture(BuildContext context) async {
    XFile? image;
    Object? cameraError;

    try {
      image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: maxWidth.toDouble(),
        imageQuality: imageQuality,
        preferredCameraDevice: CameraDevice.rear,
      );
    } catch (error) {
      cameraError = error;
    }

    if (image == null && context.mounted) {
      final useGallery = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Add a proof photo'),
          content: Text(
            cameraError == null
                ? 'No photo was taken. Choose one from your photo library instead?'
                : 'The camera is not available. Choose a photo from your library instead?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Photo library'),
            ),
          ],
        ),
      );
      if (useGallery != true) return null;
    }

    if (image == null) {
      try {
        image = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: maxWidth.toDouble(),
          imageQuality: imageQuality,
        );
      } on PlatformException catch (error) {
        throw PhotoProofException(
          'Could not open the photo library: ${error.message ?? error.code}',
        );
      }
    }

    if (image == null) return null;
    return _toDataUrl(image);
  }

  static Future<String> _toDataUrl(XFile image) async {
    final bytes = await image.readAsBytes();
    if (bytes.isEmpty) {
      throw const PhotoProofException(
        'That photo looks empty. Please try again.',
      );
    }
    if (bytes.length > maxBytes) {
      throw const PhotoProofException(
        'That photo is too large. Please choose a photo under 8 MB.',
      );
    }

    final name = image.name.toLowerCase();
    final mimeType = name.endsWith('.png')
        ? 'image/png'
        : name.endsWith('.webp')
        ? 'image/webp'
        : name.endsWith('.gif')
        ? 'image/gif'
        : name.endsWith('.heic') || name.endsWith('.heif')
        ? 'image/heic'
        : 'image/jpeg';

    return 'data:$mimeType;base64,${base64Encode(bytes)}';
  }
}
