import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../engines/figure_sequences/figure_sequences_types.dart';

class FigureMatrixWidget extends StatelessWidget {
  const FigureMatrixWidget({
    super.key,
    required this.matrix,
  });

  final MatrixSpec matrix;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _FigureMatrixPainter(matrix),
      ),
    );
  }
}

class _ColorStyle {
  const _ColorStyle(this.fill, this.stroke, this.strokeWidth);
  final Color fill;
  final Color stroke;
  final double strokeWidth;
}

const Map<MatrixColor, _ColorStyle> _colorStyles = {
  MatrixColor.black: _ColorStyle(Color(0xFF18181B), Color(0xFF09090B), 1.2),
  MatrixColor.pink: _ColorStyle(Color(0xFFEC4899), Color(0xFFBE185D), 1.2),
  MatrixColor.yellow: _ColorStyle(Color(0xFFFACC15), Color(0xFFA16207), 1.3),
  MatrixColor.green: _ColorStyle(Color(0xFF16A34A), Color(0xFF15803D), 1.2),
  MatrixColor.orange: _ColorStyle(Color(0xFFF97316), Color(0xFFC2410C), 1.2),
  MatrixColor.blue: _ColorStyle(Color(0xFF2563EB), Color(0xFF1D4ED8), 1.2),
  MatrixColor.white: _ColorStyle(Color(0xFFFFFFFF), Color(0xFF18181B), 1.8),
};

class _FigureMatrixPainter extends CustomPainter {
  _FigureMatrixPainter(this.matrix);
  final MatrixSpec matrix;

  static const double _gridTotal = 120.0;
  static const double _cell = 30.0;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / _gridTotal;
    final scaleY = size.height / _gridTotal;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // Pure white canvas matching web FigureSvg
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _gridTotal, _gridTotal),
      Paint()..color = Colors.white,
    );

    // Internal 4x4 grid dividers
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (int i = 1; i <= 3; i++) {
      final pos = i * _cell;
      canvas.drawLine(Offset(pos, 0), Offset(pos, _gridTotal), gridPaint);
      canvas.drawLine(Offset(0, pos), Offset(_gridTotal, pos), gridPaint);
    }

    // Non-overlapping figures
    for (final fig in matrix.figures) {
      _paintFigure(canvas, fig);
    }

    // Outer matrix border
    canvas.drawRect(
      const Rect.fromLTWH(0.75, 0.75, _gridTotal - 1.5, _gridTotal - 1.5),
      Paint()
        ..color = const Color(0xFF334155)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );

    canvas.restore();
  }

  void _paintFigure(Canvas canvas, MatrixFigure fig) {
    final cx = fig.col * _cell + _cell / 2;
    final cy = fig.row * _cell + _cell / 2;
    final style = _colorStyles[fig.color] ?? _colorStyles[MatrixColor.black]!;

    final fillPaint = Paint()
      ..color = style.fill
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = style.stroke
      ..strokeWidth = style.strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(fig.angle * math.pi / 180.0);

    switch (fig.shape) {
      case MatrixShape.circle:
        canvas.drawCircle(Offset.zero, 9.0, fillPaint);
        canvas.drawCircle(Offset.zero, 9.0, strokePaint);
        break;

      case MatrixShape.square:
        final rrect = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-8.5, -8.5, 17, 17),
          const Radius.circular(1.5),
        );
        canvas.drawRRect(rrect, fillPaint);
        canvas.drawRRect(rrect, strokePaint);
        break;

      case MatrixShape.diamond:
        final path = Path()
          ..moveTo(0, -10)
          ..lineTo(10, 0)
          ..lineTo(0, 10)
          ..lineTo(-10, 0)
          ..close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);
        break;

      case MatrixShape.cross:
        const arm = 3.2;
        const span = 9.2;
        final path = Path()
          ..moveTo(-arm, -span)
          ..lineTo(arm, -span)
          ..lineTo(arm, -arm)
          ..lineTo(span, -arm)
          ..lineTo(span, arm)
          ..lineTo(arm, arm)
          ..lineTo(arm, span)
          ..lineTo(-arm, span)
          ..lineTo(-arm, arm)
          ..lineTo(-span, arm)
          ..lineTo(-span, -arm)
          ..lineTo(-arm, -arm)
          ..close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);
        break;

      case MatrixShape.triangle:
        final path = Path()
          ..moveTo(0, -9.5)
          ..lineTo(9.5, 8.5)
          ..lineTo(-9.5, 8.5)
          ..close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);
        break;

      case MatrixShape.arrow:
        final path = Path()
          ..moveTo(0, -10)
          ..lineTo(8.5, -1)
          ..lineTo(3.4, -1)
          ..lineTo(3.4, 9.5)
          ..lineTo(-3.4, 9.5)
          ..lineTo(-3.4, -1)
          ..lineTo(-8.5, -1)
          ..close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);
        break;

      case MatrixShape.semicircle:
        const r = 9.5;
        final path = Path()
          ..moveTo(-r, 4)
          ..arcToPoint(
            const Offset(r, 4),
            radius: const Radius.circular(r),
            clockwise: true,
          )
          ..close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);
        break;

      case MatrixShape.lShape:
        final path = Path()
          ..moveTo(-8.5, -9)
          ..lineTo(-2, -9)
          ..lineTo(-2, 2.5)
          ..lineTo(8.5, 2.5)
          ..lineTo(8.5, 9)
          ..lineTo(-8.5, 9)
          ..close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);
        break;

      case MatrixShape.pacman:
        const r = 9.2;
        final path = Path()
          ..moveTo(0, 0)
          ..lineTo(r, 0)
          ..arcTo(
            const Rect.fromLTWH(-r, -r, r * 2, r * 2),
            0,
            1.5 * math.pi,
            false,
          )
          ..close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FigureMatrixPainter oldDelegate) =>
      oldDelegate.matrix != matrix;
}
