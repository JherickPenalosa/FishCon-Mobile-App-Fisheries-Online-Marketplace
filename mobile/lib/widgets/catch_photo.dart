import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_colors.dart';

/// Displays either a bundled asset or a selected device photo.
///
/// Place inside a bounded area, such as SizedBox or AspectRatio.
class CatchPhoto extends StatefulWidget {
  const CatchPhoto({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.semanticLabel = 'Catch photo',
  });

  final String path;
  final BoxFit fit;
  final String semanticLabel;

  @override
  State<CatchPhoto> createState() => _CatchPhotoState();
}

class _CatchPhotoState extends State<CatchPhoto> {
  Future<Uint8List>? _photoBytes;

  bool get _isAsset => widget.path.startsWith('assets/');

  @override
  void initState() {
    super.initState();
    _preparePhoto();
  }

  @override
  void didUpdateWidget(covariant CatchPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.path != widget.path) {
      _preparePhoto();
    }
  }

  void _preparePhoto() {
    // Keep the same Future during rebuilds to avoid repeated file reads.
    _photoBytes = widget.path.trim().isEmpty || _isAsset
        ? null
        : _readPhoto(widget.path);
  }

  Future<Uint8List> _readPhoto(String path) async {
    return XFile(path).readAsBytes();
  }

  Widget _placeholder() {
    return Semantics(
      label: 'Catch photo unavailable',
      image: true,
      child: const ColoredBox(
        color: AppColors.surfaceElevated,
        child: Center(
          child: ExcludeSemantics(
            child: Icon(
              Icons.set_meal_outlined,
              size: 36,
              color: AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.path.trim().isEmpty) {
      return _placeholder();
    }

    if (_isAsset) {
      return Image.asset(
        widget.path,
        width: double.infinity,
        height: double.infinity,
        fit: widget.fit,
        semanticLabel: widget.semanticLabel,
        errorBuilder: (_, error, stackTrace) {
          return _placeholder();
        },
      );
    }

    return FutureBuilder<Uint8List>(
      future: _photoBytes,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const ColoredBox(
            color: AppColors.surfaceElevated,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              ),
            ),
          );
        }

        final bytes = snapshot.data;

        if (snapshot.hasError || bytes == null || bytes.isEmpty) {
          return _placeholder();
        }

        return Image.memory(
          bytes,
          width: double.infinity,
          height: double.infinity,
          fit: widget.fit,
          gaplessPlayback: true,
          semanticLabel: widget.semanticLabel,
          errorBuilder: (_, error, stackTrace) {
            return _placeholder();
          },
        );
      },
    );
  }
}