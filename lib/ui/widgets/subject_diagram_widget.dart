import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../../engines/subject_module/subject_module_types.dart';
import '../../theme/app_colors.dart';

class SubjectDiagramWidget extends StatelessWidget {
  const SubjectDiagramWidget({
    super.key,
    required this.spec,
    this.compact = false,
  });

  final SubjectDiagramSpec spec;
  final bool compact;

  double get _aspectRatio {
    switch (spec.kind) {
      case 'circuit_parallel':
      case 'resistor_network':
        final len = spec.kind == 'circuit_parallel' ? 1 : spec.segments.length;
        final w = math.max(320.0, 72.0 + len * 84.0);
        return w / 116.0;
      case 'fourier_wave':
        return 320.0 / 112.0;
      case 'fourier_multi':
        return 360.0 / 150.0;
      case 'logic_gate':
        return spec.topology == 'or_not_out' ? 280.0 / 96.0 : 310.0 / 112.0;
      case 'potential_well':
        return 260.0 / 130.0;
      case 'crystal_axes':
        return 280.0 / 120.0;
      case 'control_loop':
        return 360.0 / 110.0;
      case 'nyquist_single':
        return 240.0 / 130.0;
      case 'nyquist_multi':
        return 260.0 / 150.0;
      case 'pole_zero':
        return 260.0 / 144.0;
      case 'rankine_ts':
        return 230.0 / 130.0;
      default:
        return 2.4;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 8 : 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: compact ? 130 : 190),
            child: AspectRatio(
              aspectRatio: _aspectRatio,
              child: CustomPaint(
                painter: _SubjectDiagramPainter(spec),
              ),
            ),
          ),
          if (spec.caption != null && spec.caption!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              spec.caption!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubjectDiagramPainter extends CustomPainter {
  _SubjectDiagramPainter(this.spec);
  final SubjectDiagramSpec spec;

  static const Color _ink = AppColors.foreground;
  static const Color _muted = AppColors.muted;
  static const Color _grid = AppColors.border;
  static const Color _accent = AppColors.accent;

  void _drawText(
    Canvas canvas,
    String text,
    Offset pos, {
    double fontSize = 10,
    FontWeight fontWeight = FontWeight.w500,
    Color color = _ink,
    TextAlign align = TextAlign.left,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontFamily: 'sans-serif',
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
    )..layout();

    double dx = pos.dx;
    if (align == TextAlign.center) {
      dx -= tp.width / 2;
    } else if (align == TextAlign.right) {
      dx -= tp.width;
    }
    tp.paint(canvas, Offset(dx, pos.dy - tp.height * 0.78));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double vw;
    final double vh;
    switch (spec.kind) {
      case 'circuit_parallel':
        vw = 320;
        vh = 116;
        break;
      case 'resistor_network':
        vw = math.max(320.0, 72.0 + spec.segments.length * 84.0);
        vh = 116;
        break;
      case 'fourier_wave':
        vw = 320;
        vh = 112;
        break;
      case 'fourier_multi':
        vw = 360;
        vh = 150;
        break;
      case 'logic_gate':
        vw = spec.topology == 'or_not_out' ? 280 : 310;
        vh = spec.topology == 'or_not_out' ? 96 : 112;
        break;
      case 'potential_well':
        vw = 260;
        vh = 130;
        break;
      case 'crystal_axes':
        vw = 280;
        vh = 120;
        break;
      case 'control_loop':
        vw = 360;
        vh = 110;
        break;
      case 'nyquist_single':
        vw = 240;
        vh = 130;
        break;
      case 'nyquist_multi':
        vw = 260;
        vh = 150;
        break;
      case 'pole_zero':
        vw = 260;
        vh = 144;
        break;
      case 'rankine_ts':
        vw = 230;
        vh = 130;
        break;
      default:
        vw = 300;
        vh = 120;
    }

    canvas.save();
    canvas.scale(size.width / vw, size.height / vh);

    switch (spec.kind) {
      case 'circuit_parallel':
        _paintResistorNetwork(
          canvas,
          [ResistorSegment.parallel(spec.resistors)],
          vw,
        );
        break;
      case 'resistor_network':
        _paintResistorNetwork(canvas, spec.segments, vw);
        break;
      case 'fourier_wave':
        _paintFourierWave(canvas);
        break;
      case 'fourier_multi':
        _paintFourierMulti(canvas);
        break;
      case 'logic_gate':
        _paintLogicGate(canvas);
        break;
      case 'potential_well':
        _paintPotentialWell(canvas);
        break;
      case 'crystal_axes':
        _paintCrystalAxes(canvas);
        break;
      case 'control_loop':
        _paintControlLoop(canvas);
        break;
      case 'nyquist_single':
        _paintNyquistSingle(canvas);
        break;
      case 'nyquist_multi':
        _paintNyquistMulti(canvas);
        break;
      case 'pole_zero':
        _paintPoleZero(canvas);
        break;
      case 'rankine_ts':
        _paintRankineTs(canvas);
        break;
    }

    canvas.restore();
  }

  void _paintResistorNetwork(
    Canvas canvas,
    List<ResistorSegment> segments,
    double totalW,
  ) {
    const double segWidth = 84;
    const double startX = 36;
    const double midY = 58;

    final wirePaint = Paint()
      ..color = _ink
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final boxFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final terminalPaint = Paint()
      ..color = _accent
      ..style = PaintingStyle.fill;

    final dotPaint = Paint()
      ..color = _ink
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(18, midY), 4, terminalPaint);
    _drawText(
      canvas,
      'A',
      const Offset(18, midY - 10),
      fontSize: 11,
      fontWeight: FontWeight.w600,
      align: TextAlign.center,
    );
    canvas.drawLine(const Offset(22, midY), const Offset(startX, midY), wirePaint);

    for (int idx = 0; idx < segments.length; idx++) {
      final seg = segments[idx];
      final x0 = startX + idx * segWidth;
      final x1 = x0 + segWidth;
      final cx = (x0 + x1) / 2;

      if (seg.type == 'series') {
        canvas.drawLine(Offset(x0, midY), Offset(cx - 24, midY), wirePaint);
        final rrect = RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 24, midY - 10, 48, 20),
          const Radius.circular(2),
        );
        canvas.drawRRect(rrect, boxFill);
        canvas.drawRRect(rrect, wirePaint);
        _drawText(
          canvas,
          '${seg.value} Ω',
          Offset(cx, midY + 3.5),
          fontSize: 10,
          fontWeight: FontWeight.w600,
          align: TextAlign.center,
        );
        canvas.drawLine(Offset(cx + 24, midY), Offset(x1, midY), wirePaint);
      } else {
        const topY = midY - 26;
        const botY = midY + 26;
        final r1 = seg.values.isNotEmpty ? seg.values[0] : 10;
        final r2 = seg.values.length > 1 ? seg.values[1] : r1;

        canvas.drawLine(Offset(x0, midY), Offset(x0 + 10, midY), wirePaint);
        canvas.drawCircle(Offset(x0 + 10, midY), 2.5, dotPaint);
        canvas.drawLine(Offset(x0 + 10, topY), Offset(x0 + 10, botY), wirePaint);

        // Top branch
        canvas.drawLine(Offset(x0 + 10, topY), Offset(cx - 22, topY), wirePaint);
        final topBox = RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 22, topY - 9, 44, 18),
          const Radius.circular(2),
        );
        canvas.drawRRect(topBox, boxFill);
        canvas.drawRRect(topBox, wirePaint);
        _drawText(
          canvas,
          '$r1 Ω',
          Offset(cx, topY + 3.5),
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          align: TextAlign.center,
        );
        canvas.drawLine(Offset(cx + 22, topY), Offset(x1 - 10, topY), wirePaint);

        // Bottom branch
        canvas.drawLine(Offset(x0 + 10, botY), Offset(cx - 22, botY), wirePaint);
        final botBox = RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 22, botY - 9, 44, 18),
          const Radius.circular(2),
        );
        canvas.drawRRect(botBox, boxFill);
        canvas.drawRRect(botBox, wirePaint);
        _drawText(
          canvas,
          '$r2 Ω',
          Offset(cx, botY + 3.5),
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          align: TextAlign.center,
        );
        canvas.drawLine(Offset(cx + 22, botY), Offset(x1 - 10, botY), wirePaint);

        canvas.drawLine(Offset(x1 - 10, topY), Offset(x1 - 10, botY), wirePaint);
        canvas.drawCircle(Offset(x1 - 10, midY), 2.5, dotPaint);
        canvas.drawLine(Offset(x1 - 10, midY), Offset(x1, midY), wirePaint);
      }
    }

    canvas.drawLine(
      Offset(startX + segments.length * segWidth, midY),
      Offset(totalW - 22, midY),
      wirePaint,
    );
    canvas.drawCircle(Offset(totalW - 18, midY), 4, terminalPaint);
    _drawText(
      canvas,
      'B',
      Offset(totalW - 18, midY - 10),
      fontSize: 11,
      fontWeight: FontWeight.w600,
      align: TextAlign.center,
    );
  }

  void _paintFourierWave(Canvas canvas) {
    final axisPaint = Paint()
      ..color = _muted
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(30, 76), const Offset(300, 76), axisPaint);
    canvas.drawLine(const Offset(165, 14), const Offset(165, 96), axisPaint);
    _drawText(canvas, 't', const Offset(303, 79), color: _muted);
    _drawText(canvas, 'f(t)', const Offset(170, 20), color: _muted);

    if (spec.amplitudeLabel != null) {
      _drawText(
        canvas,
        '+${spec.amplitudeLabel}',
        const Offset(156, 33),
        fontWeight: FontWeight.w600,
        align: TextAlign.right,
      );
    }

    final wavePath = Path();
    if (spec.variant == 'even_cos') {
      wavePath
        ..moveTo(35, 76)
        ..cubicTo(55, 76, 65, 28, 85, 28)
        ..cubicTo(105, 28, 115, 76, 135, 76)
        ..cubicTo(155, 76, 165, 28, 185, 28)
        ..cubicTo(205, 28, 215, 76, 235, 76)
        ..cubicTo(255, 76, 265, 28, 285, 28);
    } else if (spec.variant == 'sawtooth') {
      wavePath
        ..moveTo(45, 78)
        ..lineTo(105, 28)
        ..lineTo(105, 78)
        ..lineTo(165, 28)
        ..lineTo(165, 78)
        ..lineTo(225, 28)
        ..lineTo(225, 78)
        ..lineTo(285, 28)
        ..lineTo(285, 78);
    } else if (spec.variant == 'pulse') {
      wavePath
        ..moveTo(45, 76)
        ..lineTo(95, 76)
        ..lineTo(95, 30)
        ..lineTo(145, 30)
        ..lineTo(145, 76)
        ..lineTo(195, 76)
        ..lineTo(195, 30)
        ..lineTo(245, 30)
        ..lineTo(245, 76)
        ..lineTo(295, 76);
    } else {
      wavePath
        ..moveTo(35, 55)
        ..cubicTo(55, 25, 75, 25, 95, 55)
        ..cubicTo(115, 85, 135, 85, 155, 55)
        ..cubicTo(175, 25, 195, 25, 215, 55)
        ..cubicTo(235, 85, 255, 85, 275, 55);
    }

    canvas.drawPath(
      wavePath,
      Paint()
        ..color = _accent
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    if (spec.periodLabel != null) {
      final pPaint = Paint()
        ..color = _ink
        ..strokeWidth = 1.2;
      canvas.drawLine(const Offset(105, 90), const Offset(165, 90), pPaint);
      canvas.drawLine(const Offset(105, 85), const Offset(105, 95), pPaint);
      canvas.drawLine(const Offset(165, 85), const Offset(165, 95), pPaint);
      _drawText(
        canvas,
        'p = ${spec.periodLabel}',
        const Offset(135, 104),
        fontWeight: FontWeight.w600,
        align: TextAlign.center,
      );
    }
  }

  void _paintFourierMulti(Canvas canvas) {
    final bgPaint = Paint()..color = const Color(0xFFFAFAFA);
    final borderPaint = Paint()
      ..color = _grid
      ..style = PaintingStyle.stroke;
    final axisPaint = Paint()
      ..color = _muted
      ..strokeWidth = 1.0;

    void drawPanel(double ox, double oy, double axisY, String label, Path curve, Color color) {
      canvas.save();
      canvas.translate(ox, oy);
      final rrect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 164, 62),
        const Radius.circular(4),
      );
      canvas.drawRRect(rrect, bgPaint);
      canvas.drawRRect(rrect, borderPaint);
      canvas.drawLine(Offset(8, axisY), Offset(156, axisY), axisPaint);
      canvas.drawPath(
        curve,
        Paint()
          ..color = color
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke,
      );
      _drawText(canvas, label, const Offset(8, 12), fontSize: 8.5, fontWeight: FontWeight.w600);
      canvas.restore();
    }

    drawPanel(
      8,
      8,
      40,
      'Graph 1',
      Path()
        ..moveTo(14, 24)
        ..quadraticBezierTo(30, 56, 46, 24)
        ..quadraticBezierTo(62, 56, 78, 24)
        ..quadraticBezierTo(94, 56, 110, 24)
        ..quadraticBezierTo(126, 56, 142, 24)
        ..lineTo(154, 34),
      _accent,
    );

    drawPanel(
      188,
      8,
      40,
      'Graph 2',
      Path()
        ..moveTo(14, 24)
        ..quadraticBezierTo(26, 55, 38, 26)
        ..quadraticBezierTo(50, 50, 64, 31)
        ..quadraticBezierTo(80, 46, 100, 38)
        ..lineTo(154, 40),
      _ink,
    );

    drawPanel(
      8,
      80,
      50,
      'Graph 3',
      Path()
        ..moveTo(14, 48)
        ..quadraticBezierTo(95, 46, 148, 16),
      _ink,
    );

    drawPanel(
      188,
      80,
      50,
      'Graph 4',
      Path()
        ..moveTo(14, 22)
        ..lineTo(60, 30)
        ..lineTo(105, 42)
        ..lineTo(152, 46),
      _ink,
    );
  }

  void _paintLogicGate(Canvas canvas) {
    final a = spec.inputs.isNotEmpty ? spec.inputs[0] : 'A';
    final b = spec.inputs.length > 1 ? spec.inputs[1] : 'B';
    final c = spec.inputs.length > 2 ? spec.inputs[2] : 'C';

    final linePaint = Paint()
      ..color = _ink
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    if (spec.topology == 'or_not_out') {
      _drawText(canvas, a, const Offset(16, 32), fontSize: 11, fontWeight: FontWeight.w600);
      _drawText(canvas, b, const Offset(16, 66), fontSize: 11, fontWeight: FontWeight.w600);
      canvas.drawLine(const Offset(38, 28), const Offset(92, 28), linePaint);
      canvas.drawLine(const Offset(38, 62), const Offset(92, 62), linePaint);

      final gatePath = Path()
        ..moveTo(88, 18)
        ..quadraticBezierTo(112, 45, 88, 72)
        ..quadraticBezierTo(134, 72, 152, 45)
        ..quadraticBezierTo(134, 18, 88, 18)
        ..close();
      canvas.drawPath(gatePath, fillWhite);
      canvas.drawPath(gatePath, linePaint);
      _drawText(
        canvas,
        '≥1',
        const Offset(118, 49),
        fontSize: 10,
        fontWeight: FontWeight.w600,
        align: TextAlign.center,
      );

      canvas.drawCircle(const Offset(157, 45), 4.5, fillWhite);
      canvas.drawCircle(
        const Offset(157, 45),
        4.5,
        Paint()
          ..color = _accent
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke,
      );
      canvas.drawLine(const Offset(162, 45), const Offset(228, 45), linePaint);
      _drawText(
        canvas,
        'X',
        const Offset(242, 49),
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: _accent,
      );
      return;
    }

    _drawText(canvas, a, const Offset(16, 28), fontSize: 11, fontWeight: FontWeight.w600);
    _drawText(canvas, b, const Offset(16, 56), fontSize: 11, fontWeight: FontWeight.w600);
    _drawText(canvas, c, const Offset(16, 92), fontSize: 11, fontWeight: FontWeight.w600);

    canvas.drawLine(const Offset(34, 24), const Offset(82, 24), linePaint);
    canvas.drawLine(const Offset(34, 52), const Offset(82, 52), linePaint);

    final orRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(82, 16, 44, 44),
      const Radius.circular(4),
    );
    canvas.drawRRect(orRect, fillWhite);
    canvas.drawRRect(orRect, linePaint);
    _drawText(
      canvas,
      'OR',
      const Offset(104, 42),
      fontSize: 10,
      fontWeight: FontWeight.w600,
      align: TextAlign.center,
    );

    final conn1 = Path()
      ..moveTo(126, 38)
      ..lineTo(164, 38)
      ..lineTo(164, 54)
      ..lineTo(184, 54);
    final conn2 = Path()
      ..moveTo(38, 88)
      ..lineTo(164, 88)
      ..lineTo(164, 74)
      ..lineTo(184, 74);
    canvas.drawPath(conn1, linePaint);
    canvas.drawPath(conn2, linePaint);

    final andRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(184, 44, 48, 42),
      const Radius.circular(4),
    );
    canvas.drawRRect(andRect, fillWhite);
    canvas.drawRRect(
      andRect,
      Paint()
        ..color = _accent
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke,
    );
    _drawText(
      canvas,
      'AND',
      const Offset(208, 69),
      fontSize: 10,
      fontWeight: FontWeight.w600,
      align: TextAlign.center,
    );

    canvas.drawLine(const Offset(232, 65), const Offset(275, 65), linePaint);
    _drawText(
      canvas,
      'X',
      const Offset(286, 69),
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: _accent,
    );
  }

  void _paintPotentialWell(Canvas canvas) {
    final axisPaint = Paint()
      ..color = _muted
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(130, 14), const Offset(130, 116), axisPaint);
    canvas.drawLine(const Offset(24, 106), const Offset(236, 106), axisPaint);
    _drawText(canvas, 'x', const Offset(240, 109), color: _muted);
    _drawText(canvas, 'V(x)', const Offset(135, 20), color: _muted);

    final wellPath = Path()
      ..moveTo(48, 20)
      ..quadraticBezierTo(130, 165, 212, 20);
    canvas.drawPath(
      wellPath,
      Paint()
        ..color = _ink
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke,
    );

    final levelPaint = Paint()
      ..color = _accent
      ..strokeWidth = 1.6;
    canvas.drawLine(const Offset(94, 78), const Offset(166, 78), levelPaint);
    _drawText(canvas, 'n = 0', const Offset(172, 81), fontSize: 9.5, fontWeight: FontWeight.w600);
    canvas.drawLine(const Offset(76, 52), const Offset(184, 52), levelPaint);
    _drawText(canvas, 'n = 1', const Offset(190, 55), fontSize: 9.5, fontWeight: FontWeight.w600);

    _drawDashedLine(
      canvas,
      const Offset(115, 78),
      const Offset(115, 54),
      Paint()
        ..color = _accent
        ..strokeWidth = 1.5,
      2,
      2,
    );
    _drawText(
      canvas,
      'ΔE',
      const Offset(98, 68),
      fontSize: 9.5,
      fontWeight: FontWeight.w600,
      color: _accent,
    );
  }

  void _paintCrystalAxes(Canvas canvas) {
    canvas.drawCircle(const Offset(90, 88), 3, Paint()..color = _ink);
    final vecPaint = Paint()
      ..color = _accent
      ..strokeWidth = 1.8;
    canvas.drawLine(const Offset(90, 88), const Offset(90, 20), vecPaint);
    _drawText(canvas, spec.cLabel ?? 'c', const Offset(80, 24), fontSize: 10.5, fontWeight: FontWeight.w600);
    canvas.drawLine(const Offset(90, 88), const Offset(200, 88), vecPaint);
    _drawText(canvas, spec.bLabel ?? 'b', const Offset(198, 102), fontSize: 10.5, fontWeight: FontWeight.w600);
    canvas.drawLine(const Offset(90, 88), const Offset(44, 110), vecPaint);
    _drawText(canvas, spec.aLabel ?? 'a', const Offset(24, 110), fontSize: 10.5, fontWeight: FontWeight.w600);
    _drawText(canvas, spec.anglesLabel ?? '', const Offset(135, 44), fontSize: 10.5, color: _muted);
  }

  void _paintControlLoop(Canvas canvas) {
    final p = Paint()
      ..color = _ink
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final fillWhite = Paint()..color = Colors.white;

    _drawText(canvas, 'W(s)', const Offset(12, 42), fontSize: 10.5, fontWeight: FontWeight.w600);
    canvas.drawLine(const Offset(38, 38), const Offset(68, 38), p);
    canvas.drawCircle(const Offset(78, 38), 10, fillWhite);
    canvas.drawCircle(const Offset(78, 38), 10, p);
    _drawText(canvas, 'Σ', const Offset(78, 41), fontSize: 11, align: TextAlign.center);
    _drawText(canvas, '+', const Offset(60, 32), fontSize: 9);
    _drawText(canvas, '-', const Offset(85, 58), fontSize: 10, color: _accent);

    canvas.drawLine(const Offset(88, 38), const Offset(118, 38), p);
    _drawText(canvas, 'E', const Offset(102, 32), fontSize: 9.5, color: _muted);

    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(118, 24, 78, 28),
      const Radius.circular(4),
    );
    canvas.drawRRect(box, fillWhite);
    canvas.drawRRect(
      box,
      Paint()
        ..color = _accent
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke,
    );
    _drawText(
      canvas,
      'Fo(s) = R·G',
      const Offset(157, 42),
      fontSize: 10,
      fontWeight: FontWeight.w600,
      align: TextAlign.center,
    );

    canvas.drawLine(const Offset(196, 38), const Offset(242, 38), p);
    canvas.drawCircle(const Offset(252, 38), 10, fillWhite);
    canvas.drawCircle(const Offset(252, 38), 10, p);
    _drawText(canvas, '+', const Offset(252, 41), fontSize: 11, align: TextAlign.center);
    canvas.drawLine(const Offset(252, 10), const Offset(252, 28), p);
    _drawText(canvas, 'D(s)', const Offset(260, 18), fontSize: 10, fontWeight: FontWeight.w600);

    canvas.drawLine(const Offset(262, 38), const Offset(326, 38), p);
    _drawText(canvas, 'Y(s)', const Offset(334, 42), fontSize: 10.5, fontWeight: FontWeight.w600);

    final fb = Path()
      ..moveTo(300, 38)
      ..lineTo(300, 84)
      ..lineTo(78, 84)
      ..lineTo(78, 48);
    canvas.drawPath(fb, p);
    canvas.drawCircle(const Offset(300, 38), 2.5, Paint()..color = _ink);
  }

  void _paintNyquistSingle(Canvas canvas) {
    final axis = Paint()
      ..color = _muted
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(30, 40), const Offset(215, 40), axis);
    canvas.drawLine(const Offset(70, 14), const Offset(70, 116), axis);
    _drawText(canvas, 'Re', const Offset(200, 34), fontSize: 9.5, color: _muted);
    _drawText(canvas, 'j·Im', const Offset(76, 22), fontSize: 9.5, color: _muted);

    final arc = Path()
      ..moveTo(170, 40)
      ..arcToPoint(
        const Offset(70, 40),
        radius: const Radius.circular(50),
        clockwise: true,
      );
    canvas.drawPath(
      arc,
      Paint()
        ..color = _accent
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(const Offset(170, 40), 3.5, Paint()..color = _accent);
    _drawText(
      canvas,
      '1 (ω=0)',
      const Offset(170, 31),
      fontSize: 9.5,
      fontWeight: FontWeight.w600,
      align: TextAlign.center,
    );
    if (spec.cornerLabel != null) {
      _drawText(
        canvas,
        'ω -> ∞ at origin',
        const Offset(135, 108),
        fontSize: 9.5,
        color: _muted,
        align: TextAlign.center,
      );
    }
  }

  void _paintNyquistMulti(Canvas canvas) {
    final axis = Paint()
      ..color = _muted
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(20, 75), const Offset(240, 75), axis);
    canvas.drawLine(const Offset(130, 12), const Offset(130, 138), axis);
    _drawText(canvas, 'Re', const Offset(225, 69), fontSize: 9.5, color: _muted);
    _drawText(canvas, 'j·Im', const Offset(136, 22), fontSize: 9.5, color: _muted);

    final c3 = Path()
      ..moveTo(96, 132)
      ..quadraticBezierTo(108, 88, 130, 75);
    canvas.drawPath(
      c3,
      Paint()
        ..color = _ink
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke,
    );
    _drawText(canvas, '3', const Offset(88, 134), fontWeight: FontWeight.w700);

    final c2 = Path()
      ..moveTo(50, 40)
      ..quadraticBezierTo(82, 42, 130, 75);
    _drawDashedPath(
      canvas,
      c2,
      Paint()
        ..color = _muted
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke,
    );
    _drawText(canvas, '2', const Offset(42, 40), fontWeight: FontWeight.w700);

    final c1 = Path()
      ..moveTo(185, 28)
      ..quadraticBezierTo(165, 65, 130, 75);
    canvas.drawPath(
      c1,
      Paint()
        ..color = _accent
        ..strokeWidth = 2.1
        ..style = PaintingStyle.stroke,
    );
    _drawText(canvas, '1', const Offset(191, 30), fontWeight: FontWeight.w700, color: _accent);
  }

  void _paintPoleZero(Canvas canvas) {
    const ox = 150.0;
    const oy = 72.0;
    const scale = 22.0;
    final axis = Paint()
      ..color = _muted
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(20, oy), const Offset(240, oy), axis);
    canvas.drawLine(const Offset(ox, 12), const Offset(ox, 132), axis);
    _drawText(canvas, 'σ', const Offset(228, oy - 6), fontSize: 9.5, color: _muted);
    _drawText(canvas, 'jω', const Offset(ox + 6, 22), fontSize: 9.5, color: _muted);

    final tickPaint = Paint()
      ..color = _muted
      ..strokeWidth = 1.0;
    for (final tick in [-4, -3, -2, -1, 1, 2]) {
      final tx = ox + tick * scale;
      canvas.drawLine(Offset(tx, oy - 3), Offset(tx, oy + 3), tickPaint);
      _drawText(
        canvas,
        '$tick',
        Offset(tx, oy + 12),
        fontSize: 8,
        color: _muted,
        align: TextAlign.center,
      );
    }

    for (final z in spec.zeros) {
      final cx = ox + z[0] * scale;
      final cy = oy - z[1] * scale;
      canvas.drawCircle(Offset(cx, cy), 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(
        Offset(cx, cy),
        4.5,
        Paint()
          ..color = _accent
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke,
      );
    }

    final polePaint = Paint()
      ..color = _ink
      ..strokeWidth = 1.8;
    for (final p in spec.poles) {
      final px = ox + p[0] * scale;
      final py = oy - p[1] * scale;
      canvas.drawLine(Offset(px - 4, py - 4), Offset(px + 4, py + 4), polePaint);
      canvas.drawLine(Offset(px - 4, py + 4), Offset(px + 4, py - 4), polePaint);
      if (p[1] != 0) {
        _drawText(
          canvas,
          p[1] > 0 ? '+${p[1]}j' : '${p[1]}j',
          Offset(px - 8, py + 3),
          fontSize: 8,
          color: _muted,
          align: TextAlign.right,
        );
      }
    }
  }

  void _paintRankineTs(Canvas canvas) {
    final axis = Paint()
      ..color = _muted
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(32, 14), const Offset(32, 112), axis);
    canvas.drawLine(const Offset(32, 112), const Offset(212, 112), axis);
    _drawText(canvas, 'T', const Offset(24, 22), fontWeight: FontWeight.w600, color: _muted);
    _drawText(canvas, 's', const Offset(206, 106), fontWeight: FontWeight.w600, color: _muted);

    final dome = Path()
      ..moveTo(56, 106)
      ..quadraticBezierTo(112, 18, 178, 106);
    _drawDashedPath(
      canvas,
      dome,
      Paint()
        ..color = _grid
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke,
    );

    final Path cyclePath;
    if (spec.variant == 'reheat') {
      cyclePath = Path()
        ..moveTo(74, 96)
        ..lineTo(74, 76)
        ..lineTo(100, 42)
        ..lineTo(146, 42)
        ..lineTo(146, 68)
        ..lineTo(166, 48)
        ..lineTo(166, 96)
        ..close();
    } else if (spec.variant == 'superheat') {
      cyclePath = Path()
        ..moveTo(74, 96)
        ..lineTo(74, 76)
        ..lineTo(100, 42)
        ..lineTo(146, 42)
        ..lineTo(168, 24)
        ..lineTo(168, 96)
        ..close();
    } else if (spec.variant == 'isochoric') {
      cyclePath = Path()
        ..moveTo(74, 96)
        ..lineTo(96, 48)
        ..quadraticBezierTo(124, 44, 158, 58)
        ..lineTo(146, 96)
        ..close();
    } else {
      cyclePath = Path()
        ..moveTo(74, 96)
        ..lineTo(74, 76)
        ..lineTo(100, 42)
        ..lineTo(158, 42)
        ..lineTo(158, 96)
        ..close();
    }

    canvas.drawPath(
      cyclePath,
      Paint()
        ..color = _accent
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Paint paint,
    double dash,
    double gap,
  ) {
    final total = (p2 - p1).distance;
    final dir = (p2 - p1) / total;
    double d = 0;
    while (d < total) {
      final start = p1 + dir * d;
      final end = p1 + dir * math.min(d + dash, total);
      canvas.drawLine(start, end, paint);
      d += dash + gap;
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + 4, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += 6;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SubjectDiagramPainter oldDelegate) =>
      oldDelegate.spec != spec;
}
