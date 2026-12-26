import 'figure_sequences_types.dart';

int normalizeQuarterAngle(int deg) {
  final norm = (((deg / 90).round() * 90) % 360 + 360) % 360;
  if (norm == 90 || norm == 180 || norm == 270) return norm;
  return 0;
}

bool hasOverlap(List<MatrixFigure> figures) {
  final seen = <int>{};
  for (final fig in figures) {
    if (fig.row < 0 ||
        fig.row >= figureMatrixSize ||
        fig.col < 0 ||
        fig.col >= figureMatrixSize) {
      return true;
    }
    final cell = fig.row * figureMatrixSize + fig.col;
    if (!seen.add(cell)) return true;
  }
  return false;
}

String serializeMatrix(MatrixSpec spec) {
  final sorted = List<MatrixFigure>.from(spec.figures)
    ..sort((a, b) {
      final cellA = a.row * figureMatrixSize + a.col;
      final cellB = b.row * figureMatrixSize + b.col;
      if (cellA != cellB) return cellA.compareTo(cellB);
      if (a.shape != b.shape) return a.shape.name.compareTo(b.shape.name);
      if (a.color != b.color) return a.color.name.compareTo(b.color.name);
      return a.angle.compareTo(b.angle);
    });

  return sorted
      .map(
        (f) =>
            '${f.row},${f.col}:${f.shape.name},${f.color.name},${normalizeQuarterAngle(f.angle)}',
      )
      .join('|');
}
