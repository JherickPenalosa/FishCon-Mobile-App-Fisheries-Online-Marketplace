import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Selects catch photos for use during the current app session.
class CatchPhotoService {
  CatchPhotoService._();

  static const int maxPhotos = 3;
  static final ImagePicker _picker = ImagePicker();

  /// Adds gallery photos while preserving the existing selection.
  ///
  /// Returns the complete updated list, or null when cancelled
  /// or when selection cannot be completed.
  static Future<List<String>?> selectPhotos(
    BuildContext context,
    List<String> currentPhotos,
  ) async {
    final existing = List<String>.of(currentPhotos);
    final remaining = maxPhotos - existing.length;

    if (remaining <= 0) {
      _showMessage(
        context,
        'You already have 3 photos. Remove one before adding another.',
      );
      return null;
    }

    try {
      final List<XFile> selected;

      if (remaining == 1) {
        final photo = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 85,
          requestFullMetadata: false,
        );

        selected = photo == null ? <XFile>[] : [photo];
      } else {
        selected = await _picker.pickMultiImage(
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 85,
          limit: remaining,
          requestFullMetadata: false,
        );
      }

      if (!context.mounted || selected.isEmpty) {
        return null;
      }

      final updated = <String>{
        ...existing,
        ...selected.map((photo) => photo.path),
      }.toList();

      // Some platforms may ignore the picker's selection limit.
      if (updated.length > maxPhotos) {
        _showMessage(
          context,
          'Choose up to $remaining more '
          '${remaining == 1 ? 'photo' : 'photos'}.',
        );
        return null;
      }

      return updated;
    } on PlatformException {
      if (context.mounted) {
        _showMessage(
          context,
          'Unable to open photos. Check photo permissions '
          'in your device settings and try again.',
        );
      }

      return null;
    } catch (_) {
      if (context.mounted) {
        _showMessage(
          context,
          'Unable to select photos. Please try again.',
        );
      }

      return null;
    }
  }

  static void _showMessage(
    BuildContext context,
    String message,
  ) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}