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

  int _attempt = 0;
  Widget _frame(
    BuildContext context,
    Widget child,
    int? frame,
    bool synchronous,
  ) {
    if (synchronous || frame != null) return child;
    return _placeholder(loading: true);
  }

  Widget _placeholder({bool loading = false}) {
    final c = context.fishColors;
    final retry = !loading && widget.path.trim().isNotEmpty;
    return Semantics(
      label: loading
          ? 'Loading ${widget.semanticLabel}'
          : '${widget.semanticLabel} unavailable',
      liveRegion: true,
      child: ColoredBox(
        color: c.surfaceElevated,
        child: LayoutBuilder(
          builder: (context, bounds) {
            final wide = bounds.maxWidth >= 240 && bounds.maxHeight >= 115;
            if (loading) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  if (wide)
                    FractionallySizedBox(
                      widthFactor: .7,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final fraction in [0.57, 1.0, .78])
                            FractionallySizedBox(
                              widthFactor: fraction,
                              child: Container(
                                height: 12,
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: c.border,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (!wide) Icon(Icons.image_outlined, color: c.textMuted),
                  if (wide)
                    Positioned(
                      bottom: 8,
                      child: Text(
                        'Loading image...',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ),
                ],
              );
            }
            if (!retry) {
              return Center(
                child: Icon(Icons.set_meal_outlined, color: c.textMuted),
              );
            }
            void reload() => setState(() {
              _attempt++;
              _preparePhoto();
            });
            return Center(
              child: wide
                  ? TextButton.icon(
                      onPressed: reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Image unavailable. Retry'),
                    )
                  : IconButton(
                      tooltip: 'Retry image',
                      onPressed: reload,
                      icon: const Icon(Icons.refresh),
                    ),
            );
          },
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
        key: ValueKey(_attempt),
        frameBuilder: _frame,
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
          return _placeholder(loading: true);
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
          key: ValueKey(_attempt),
          frameBuilder: _frame,
          semanticLabel: widget.semanticLabel,
          errorBuilder: (_, error, stackTrace) {
            return _placeholder();
          },
        );
      },
    );
  }
}
