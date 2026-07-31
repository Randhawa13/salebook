import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../generated/app_localizations.dart';

class CustomCropScreen extends StatefulWidget {
  final String imagePath;

  const CustomCropScreen({super.key, required this.imagePath});

  @override
  State<CustomCropScreen> createState() => _CustomCropScreenState();
}

class _CustomCropScreenState extends State<CustomCropScreen> {
  ui.Image? _image;
  bool _loaded = false;

  // Crop rectangle in image coordinates
  Rect _cropRect = Rect.zero;
  Size _imageSize = Size.zero;
  Size _displaySize = Size.zero;
  Offset _imageOffset = Offset.zero;
  double _scale = 1.0;

  // Drag state
  bool _isDragging = false;
  DragMode _dragMode = DragMode.none;
  Offset _dragStart = Offset.zero;
  Rect _cropStart = Rect.zero;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final file = File(widget.imagePath);
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();

    _image = frame.image;
    _imageSize = Size(_image!.width.toDouble(), _image!.height.toDouble());
    _loaded = true;

    // Initialize crop rect to center 80% of image
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initCropRect();
    });
  }

  void _initCropRect() {
    final screen = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;
    final availableH = screen.height - padding.top - padding.bottom - 140;

    // Calculate how image is displayed (fit contain)
    final imageAspect = _imageSize.width / _imageSize.height;
    final screenAspect = screen.width / availableH;

    if (imageAspect > screenAspect) {
      _displaySize = Size(screen.width, screen.width / imageAspect);
      _imageOffset = Offset(
        0,
        (availableH - _displaySize.height) / 2 + padding.top,
      );
    } else {
      _displaySize = Size(availableH * imageAspect, availableH);
      _imageOffset = Offset(
        (screen.width - _displaySize.width) / 2,
        padding.top,
      );
    }

    _scale = _displaySize.width / _imageSize.width;

    // Initial crop: center, 75% of display
    final cropW = _displaySize.width * 0.75;
    final cropH = cropW * 1.3;
    final cx = _imageOffset.dx + (_displaySize.width - cropW) / 2;
    final cy = _imageOffset.dy + (_displaySize.height - cropH) / 2;

    setState(() {
      _cropRect = Rect.fromLTWH(cx, cy, cropW, cropH);
    });
  }

  Future<String?> _doCrop() async {
    if (_image == null) return null;

    try {
      // Convert display crop rect to image coordinates
      final imgX = ((_cropRect.left - _imageOffset.dx) / _scale).round();
      final imgY = ((_cropRect.top - _imageOffset.dy) / _scale).round();
      final imgW = (_cropRect.width / _scale).round();
      final imgH = (_cropRect.height / _scale).round();

      final file = File(widget.imagePath);
      final bytes = await file.readAsBytes();
      final original = img.decodeImage(bytes);
      if (original == null) return null;

      final cropped = img.copyCrop(
        original,
        x: imgX.clamp(0, original.width - 1),
        y: imgY.clamp(0, original.height - 1),
        width: imgW.clamp(1, original.width - imgX),
        height: imgH.clamp(1, original.height - imgY),
      );

      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/crop_${DateTime.now().millisecondsSinceEpoch}.png';
      final outFile = File(path);
      await outFile.writeAsBytes(img.encodePng(cropped));
      return path;
    } catch (e) {
      return null;
    }
  }

  DragMode _getDragMode(Offset pos) {
    const handleSize = 32.0;

    // Corner handles
    if (_inHandle(pos, _cropRect.topLeft, handleSize)) return DragMode.topLeft;
    if (_inHandle(pos, _cropRect.topRight, handleSize))
      return DragMode.topRight;
    if (_inHandle(pos, _cropRect.bottomLeft, handleSize))
      return DragMode.bottomLeft;
    if (_inHandle(pos, _cropRect.bottomRight, handleSize))
      return DragMode.bottomRight;

    // Edge handles
    if (_inHandle(pos, Offset(_cropRect.center.dx, _cropRect.top), handleSize))
      return DragMode.top;
    if (_inHandle(
      pos,
      Offset(_cropRect.center.dx, _cropRect.bottom),
      handleSize,
    ))
      return DragMode.bottom;
    if (_inHandle(pos, Offset(_cropRect.left, _cropRect.center.dy), handleSize))
      return DragMode.left;
    if (_inHandle(
      pos,
      Offset(_cropRect.right, _cropRect.center.dy),
      handleSize,
    ))
      return DragMode.right;

    // Inside crop
    if (_cropRect.contains(pos)) return DragMode.move;

    return DragMode.none;
  }

  bool _inHandle(Offset pos, Offset center, double size) {
    return (pos.dx - center.dx).abs() < size / 2 &&
        (pos.dy - center.dy).abs() < size / 2;
  }

  void _onPanStart(DragStartDetails details) {
    final pos = details.globalPosition;
    final mode = _getDragMode(pos);
    if (mode == DragMode.none) return;

    setState(() {
      _isDragging = true;
      _dragMode = mode;
      _dragStart = pos;
      _cropStart = _cropRect;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;

    final delta = details.globalPosition - _dragStart;
    setState(() {
      _cropRect = _applyDrag(delta);
      _cropRect = _constrainCrop(_cropRect);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _isDragging = false;
      _dragMode = DragMode.none;
    });
  }

  Rect _applyDrag(Offset delta) {
    final r = _cropStart;
    final minSize = 60.0;

    switch (_dragMode) {
      case DragMode.move:
        return r.shift(delta);
      case DragMode.topLeft:
        return Rect.fromLTRB(
          (r.left + delta.dx).clamp(_imageOffset.dx, r.right - minSize),
          (r.top + delta.dy).clamp(_imageOffset.dy, r.bottom - minSize),
          r.right,
          r.bottom,
        );
      case DragMode.topRight:
        return Rect.fromLTRB(
          r.left,
          (r.top + delta.dy).clamp(_imageOffset.dy, r.bottom - minSize),
          (r.right + delta.dx).clamp(
            r.left + minSize,
            _imageOffset.dx + _displaySize.width,
          ),
          r.bottom,
        );
      case DragMode.bottomLeft:
        return Rect.fromLTRB(
          (r.left + delta.dx).clamp(_imageOffset.dx, r.right - minSize),
          r.top,
          r.right,
          (r.bottom + delta.dy).clamp(
            r.top + minSize,
            _imageOffset.dy + _displaySize.height,
          ),
        );
      case DragMode.bottomRight:
        return Rect.fromLTRB(
          r.left,
          r.top,
          (r.right + delta.dx).clamp(
            r.left + minSize,
            _imageOffset.dx + _displaySize.width,
          ),
          (r.bottom + delta.dy).clamp(
            r.top + minSize,
            _imageOffset.dy + _displaySize.height,
          ),
        );
      case DragMode.top:
        return Rect.fromLTRB(
          r.left,
          (r.top + delta.dy).clamp(_imageOffset.dy, r.bottom - minSize),
          r.right,
          r.bottom,
        );
      case DragMode.bottom:
        return Rect.fromLTRB(
          r.left,
          r.top,
          r.right,
          (r.bottom + delta.dy).clamp(
            r.top + minSize,
            _imageOffset.dy + _displaySize.height,
          ),
        );
      case DragMode.left:
        return Rect.fromLTRB(
          (r.left + delta.dx).clamp(_imageOffset.dx, r.right - minSize),
          r.top,
          r.right,
          r.bottom,
        );
      case DragMode.right:
        return Rect.fromLTRB(
          r.left,
          r.top,
          (r.right + delta.dx).clamp(
            r.left + minSize,
            _imageOffset.dx + _displaySize.width,
          ),
          r.bottom,
        );
      default:
        return r;
    }
  }

  Rect _constrainCrop(Rect r) {
    final left = r.left.clamp(
      _imageOffset.dx,
      _imageOffset.dx + _displaySize.width - 60,
    );
    final top = r.top.clamp(
      _imageOffset.dy,
      _imageOffset.dy + _displaySize.height - 60,
    );
    final right = r.right.clamp(
      _imageOffset.dx + 60,
      _imageOffset.dx + _displaySize.width,
    );
    final bottom = r.bottom.clamp(
      _imageOffset.dy + 60,
      _imageOffset.dy + _displaySize.height,
    );
    return Rect.fromLTRB(left, top, right, bottom);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Image
          if (_loaded && _image != null)
            Positioned(
              left: _imageOffset.dx,
              top: _imageOffset.dy,
              width: _displaySize.width,
              height: _displaySize.height,
              child: RawImage(image: _image, fit: BoxFit.fill),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          // Dark overlay with crop hole
          if (_loaded)
            GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: CustomPaint(
                size: size,
                painter: _CropOverlayPainter(
                  cropRect: _cropRect,
                  dragMode: _dragMode,
                  isDragging: _isDragging,
                ),
              ),
            ),

          // Top hint
          if (_loaded)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  l10n.dragEdgesCrop,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(color: Colors.white70),
                ),
              ),
            ),

          // Bottom buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 20,
                top: 24,
                left: 24,
                right: 24,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.9),
                  ],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Cancel (X)
                  _bottomButton(
                    icon: Icons.close_rounded,
                    bgColor: Colors.white.withValues(alpha: 0.15),
                    onTap: () => Navigator.pop(context),
                  ),

                  // Reset
                  GestureDetector(
                    onTap: _initCropRect,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppRadius.xxl),
                      ),
                      child: Text(
                        l10n.reset,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  // Done (tick)
                  _bottomButton(
                    icon: Icons.check_rounded,
                    bgColor: AppColors.primary,
                    onTap: () async {
                      final path = await _doCrop();
                      if (mounted)
                        Navigator.pop(context, path ?? widget.imagePath);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomButton({
    required IconData icon,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}

enum DragMode {
  none,
  move,
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
  top,
  bottom,
  left,
  right,
}

class _CropOverlayPainter extends CustomPainter {
  final Rect cropRect;
  final DragMode dragMode;
  final bool isDragging;

  _CropOverlayPainter({
    required this.cropRect,
    required this.dragMode,
    required this.isDragging,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Dark overlay
    final overlayPaint = Paint()..color = Colors.black.withValues(alpha: 0.65);
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRect(cropRect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, overlayPaint);

    // Crop border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(cropRect, borderPaint);

    // Grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final cw = cropRect.width / 3;
    final ch = cropRect.height / 3;
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(cropRect.left + cw * i, cropRect.top),
        Offset(cropRect.left + cw * i, cropRect.bottom),
        gridPaint,
      );
      canvas.drawLine(
        Offset(cropRect.left, cropRect.top + ch * i),
        Offset(cropRect.right, cropRect.top + ch * i),
        gridPaint,
      );
    }

    // Corner handles (L-shape)
    final handlePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    final handleLen = 24.0;

    _drawCorner(canvas, cropRect.topLeft, true, true, handleLen, handlePaint);
    _drawCorner(canvas, cropRect.topRight, true, false, handleLen, handlePaint);
    _drawCorner(
      canvas,
      cropRect.bottomLeft,
      false,
      true,
      handleLen,
      handlePaint,
    );
    _drawCorner(
      canvas,
      cropRect.bottomRight,
      false,
      false,
      handleLen,
      handlePaint,
    );

    // Edge dots (visible handles)
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final dotRadius = 5.0;

    canvas.drawCircle(
      Offset(cropRect.center.dx, cropRect.top),
      dotRadius,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(cropRect.center.dx, cropRect.bottom),
      dotRadius,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(cropRect.left, cropRect.center.dy),
      dotRadius,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(cropRect.right, cropRect.center.dy),
      dotRadius,
      dotPaint,
    );
  }

  void _drawCorner(
    Canvas canvas,
    Offset corner,
    bool top,
    bool left,
    double len,
    Paint paint,
  ) {
    final dx = left ? -1 : 1;
    final dy = top ? -1 : 1;
    final offset = 2.0;

    final path = Path()
      ..moveTo(
        corner.dx + (left ? -offset : offset),
        corner.dy + dy * (len + offset),
      )
      ..lineTo(
        corner.dx + (left ? -offset : offset),
        corner.dy + (top ? -offset : offset),
      )
      ..lineTo(
        corner.dx + dx * (len + offset),
        corner.dy + (top ? -offset : offset),
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter old) =>
      old.cropRect != cropRect ||
      old.dragMode != dragMode ||
      old.isDragging != isDragging;
}
