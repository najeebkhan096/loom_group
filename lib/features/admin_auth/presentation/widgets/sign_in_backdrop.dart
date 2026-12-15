import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// The sign-in page's background: a soft wash with a woven-thread pattern,
/// a nod to the Loons name, that fades out behind the form.
///
/// Purely decorative: it is hidden from screen readers, static (nothing to
/// animate or distract), and repaints independently of the form.
class SignInBackdrop extends StatelessWidget {
  const SignInBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ExcludeSemantics(child: RepaintBoundary(child: _Decoration())),
        child,
      ],
    );
  }
}

class _Decoration extends StatelessWidget {
  const _Decoration();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.background, AppColors.accentTint],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Two soft glows give the wash some depth.
          const _Glow(alignment: Alignment(-1.1, -1.2), size: 520),
          const _Glow(alignment: Alignment(1.15, 1.2), size: 460),
          // The weave, visible at the edges and clear behind the form.
          ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const RadialGradient(
              radius: 0.75,
              colors: [Colors.transparent, Colors.white],
              stops: [0.45, 1],
            ).createShader(bounds),
            child: const CustomPaint(
              painter: WeavePainter(),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.alignment, required this.size});

  final Alignment alignment;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              AppColors.accent.withValues(alpha: 0.10),
              AppColors.accent.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paints a plain weave: warp threads run down, weft threads run across,
/// and at each crossing one passes over the other in a checkerboard.
///
/// The thread that passes under is interrupted by a thin gap on either side
/// of the one on top, which is what makes it read as woven, not a grid.
class WeavePainter extends CustomPainter {
  const WeavePainter({this.spacing = 36, this.color = AppColors.accent});

  /// Distance between neighbouring threads.
  final double spacing;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // A layer of its own, so clearing the gaps can't punch through to the
    // gradient's pixels.
    canvas.saveLayer(Offset.zero & size, Paint());
    final thread = Paint()
      ..color = color.withValues(alpha: 0.11)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    // Clears to transparent, so the gaps show whatever is behind the weave.
    final gap = Paint()
      ..blendMode = BlendMode.clear
      ..strokeWidth = 6;

    final columns = (size.width / spacing).ceil() + 1;
    final rows = (size.height / spacing).ceil() + 1;
    const half = 0.5;

    // Under-threads first: every thread is drawn whole.
    for (var i = 0; i < columns; i++) {
      final x = i * spacing;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), thread);
    }
    for (var j = 0; j < rows; j++) {
      final y = j * spacing;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), thread);
    }

    // Then, at each crossing, the thread on top is redrawn over a gap cut
    // in the one beneath. Over and under alternate like a checkerboard.
    for (var i = 0; i < columns; i++) {
      for (var j = 0; j < rows; j++) {
        final centre = Offset(i * spacing, j * spacing);
        final reach = spacing * half - 4;
        final weftOnTop = (i + j).isEven;
        final along = weftOnTop ? const Offset(1, 0) : const Offset(0, 1);
        final start = centre - along * reach;
        final end = centre + along * reach;
        canvas
          ..drawLine(start, end, gap)
          ..drawLine(start, end, thread);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(WeavePainter oldDelegate) =>
      oldDelegate.spacing != spacing || oldDelegate.color != color;
}
