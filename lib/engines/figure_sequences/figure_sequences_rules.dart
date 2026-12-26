import 'dart:math';

import '../../models/platform_module.dart';
import 'figure_sequences_serialize.dart';
import 'figure_sequences_types.dart';

final _rng = Random();

class GeneratedRuleOutput {
  const GeneratedRuleOutput({
    required this.ruleFamily,
    required this.category,
    required this.frames,
    required this.image1Distractors,
    required this.image2Distractors,
    required this.explanation,
  });

  final String ruleFamily;
  final String category;
  final List<MatrixSpec> frames;
  final List<MatrixSpec> image1Distractors;
  final List<MatrixSpec> image2Distractors;
  final String explanation;
}

class FigureRuleTemplate {
  const FigureRuleTemplate({
    required this.family,
    required this.category,
    required this.difficulties,
    required this.build,
  });

  final String family;
  final String category;
  final List<StudyDifficulty> difficulties;
  final GeneratedRuleOutput? Function(StudyDifficulty difficulty) build;
}

const List<MatrixColor> _colors = MatrixColor.values;

const List<MatrixColor> _chromaticColors = [
  MatrixColor.black,
  MatrixColor.pink,
  MatrixColor.yellow,
  MatrixColor.green,
  MatrixColor.orange,
  MatrixColor.blue,
];

const List<MatrixShape> _allShapes = MatrixShape.values;

const List<(int, int)> _outerPerimeter = [
  (0, 0),
  (0, 1),
  (0, 2),
  (0, 3),
  (1, 3),
  (2, 3),
  (3, 3),
  (3, 2),
  (3, 1),
  (3, 0),
  (2, 0),
  (1, 0),
];

const List<(int, int)> _innerRing = [
  (1, 1),
  (1, 2),
  (2, 2),
  (2, 1),
];

T _pick<T>(List<T> items) => items[_rng.nextInt(items.length)];

int _randInt(int min, int max) => min + _rng.nextInt(max - min + 1);

List<T> _shuffleCopy<T>(List<T> items) {
  final copy = List<T>.from(items);
  for (int i = copy.length - 1; i > 0; i--) {
    final j = _rng.nextInt(i + 1);
    final tmp = copy[i];
    copy[i] = copy[j];
    copy[j] = tmp;
  }
  return copy;
}

int _mod(int n, int m) => ((n % m) + m) % m;

String _shapeName(MatrixShape s) {
  switch (s) {
    case MatrixShape.lShape:
      return 'L-shape';
    case MatrixShape.semicircle:
      return 'semicircle';
    case MatrixShape.pacman:
      return 'notched circle';
    default:
      return s.name;
  }
}

class _ColorSpec {
  _ColorSpec(this.frames, this.summary);
  final List<MatrixColor> frames;
  final String summary;
}

class _AngleSpec {
  _AngleSpec(this.frames, this.summary);
  final List<int> frames;
  final String summary;
}

class _TrackSpec {
  _TrackSpec(this.positions, this.summary);
  final List<(int, int)> positions;
  final String summary;
}

_ColorSpec _buildColorPattern(String mode) {
  final pool = _shuffleCopy(_colors);
  if (mode == 'const') {
    final c = _pick(_chromaticColors);
    return _ColorSpec(
      List.filled(totalSequenceFrames, c),
      'stays ${c.name}',
    );
  }
  if (mode == 'alt2') {
    final c0 = pool[0];
    final c1 = pool[1];
    return _ColorSpec(
      List.generate(totalSequenceFrames, (t) => t.isEven ? c0 : c1),
      'alternates ${c0.name} <-> ${c1.name}',
    );
  }
  if (mode == 'cycle3') {
    final c0 = pool[0];
    final c1 = pool[1];
    final c2 = pool[2];
    return _ColorSpec(
      List.generate(totalSequenceFrames, (t) => [c0, c1, c2][t % 3]),
      'cycles colors (${c0.name} -> ${c1.name} -> ${c2.name})',
    );
  }

  final ring = pool.sublist(0, 5);
  final frames = <MatrixColor>[];
  int idx = 0;
  for (int t = 0; t < totalSequenceFrames; t++) {
    frames.add(ring[_mod(idx, 5)]);
    idx += t + 1;
  }
  return _ColorSpec(
    frames,
    'advances +1, +2, +3, ... colors along a 5-color cycle (${ring.map((c) => c.name).join(' -> ')})',
  );
}

_AngleSpec _buildAnglePattern(MatrixShape shape, String mode) {
  final start = _pick([0, 90, 180, 270]);
  final isDir = directionalMatrixShapes.contains(shape);
  if (!isDir || mode == 'const') {
    return _AngleSpec(
      List.filled(totalSequenceFrames, start),
      'keeps fixed orientation',
    );
  }
  if (mode == 'cw90') {
    return _AngleSpec(
      List.generate(
        totalSequenceFrames,
        (t) => normalizeQuarterAngle(start + t * 90),
      ),
      'rotates 90 deg clockwise each step',
    );
  }
  if (mode == 'ccw90') {
    return _AngleSpec(
      List.generate(
        totalSequenceFrames,
        (t) => normalizeQuarterAngle(start - t * 90),
      ),
      'rotates 90 deg counterclockwise each step',
    );
  }
  if (mode == 'flip180') {
    return _AngleSpec(
      List.generate(
        totalSequenceFrames,
        (t) => normalizeQuarterAngle(start + t * 180),
      ),
      'flips 180 deg each step',
    );
  }
  return _AngleSpec(
    List.generate(
      totalSequenceFrames,
      (t) => normalizeQuarterAngle(start + ((t * (t + 1)) ~/ 2) * 90),
    ),
    'rotates +90, +180, +270, +360, +450 deg clockwise',
  );
}

List<int> _simulateBounce1D(
  int startPos,
  int startDir,
  int Function(int t) stepSchedule,
) {
  final out = <int>[startPos];
  int pos = startPos;
  int dir = startDir;
  for (int t = 0; t < totalSequenceFrames - 1; t++) {
    final steps = stepSchedule(t);
    for (int s = 0; s < steps; s++) {
      if (pos + dir < 0 || pos + dir >= figureMatrixSize) {
        dir = -dir;
      }
      pos += dir;
    }
    out.add(pos);
  }
  return out;
}

_TrackSpec _buildHorizontalBounceTrack(int row, bool accel, [int stepSize = 1]) {
  final col0 = _pick([0, 1, 2, 3]);
  final dir0 = col0 == 0 ? 1 : (col0 == 3 ? -1 : _pick([1, -1]));
  final cols = _simulateBounce1D(col0, dir0, (t) => accel ? t + 1 : stepSize);
  return _TrackSpec(
    cols.map((c) => (row, c)).toList(),
    accel
        ? 'bounces horizontally across row ${row + 1} by +1, +2, +3, +4, +5 cells'
        : 'bounces horizontally across row ${row + 1} by $stepSize cell${stepSize > 1 ? 's' : ''}',
  );
}

_TrackSpec _buildVerticalBounceTrack(int col, bool accel, [int stepSize = 1]) {
  final row0 = _pick([0, 1, 2, 3]);
  final dir0 = row0 == 0 ? 1 : (row0 == 3 ? -1 : _pick([1, -1]));
  final rows = _simulateBounce1D(row0, dir0, (t) => accel ? t + 1 : stepSize);
  return _TrackSpec(
    rows.map((r) => (r, col)).toList(),
    accel
        ? 'bounces vertically along column ${col + 1} by +1, +2, +3, +4, +5 cells'
        : 'bounces vertically along column ${col + 1} by $stepSize cell${stepSize > 1 ? 's' : ''}',
  );
}

_TrackSpec _buildDiagonalBounceTrack(bool accel) {
  int r = _randInt(0, 3);
  int c = _randInt(0, 3);
  int dr = r == 0 ? 1 : (r == 3 ? -1 : _pick([1, -1]));
  int dc = c == 0 ? 1 : (c == 3 ? -1 : _pick([1, -1]));
  final positions = <(int, int)>[(r, c)];

  for (int t = 0; t < totalSequenceFrames - 1; t++) {
    final steps = accel ? t + 1 : 1;
    for (int s = 0; s < steps; s++) {
      if (r + dr < 0 || r + dr >= figureMatrixSize) dr = -dr;
      if (c + dc < 0 || c + dc >= figureMatrixSize) dc = -dc;
      r += dr;
      c += dc;
    }
    positions.add((r, c));
  }

  return _TrackSpec(
    positions,
    accel
        ? 'moves diagonally (bouncing off walls) by +1, +2, +3, +4, +5 cells'
        : 'moves diagonally by 1 cell per step, bouncing off matrix edges',
  );
}

_TrackSpec _buildPerimeterTrack(bool accel, [int stepSize = 1, int? dirOpt]) {
  final int dir = dirOpt ?? _pick<int>([1, -1]);
  final startIdx = _randInt(0, _outerPerimeter.length - 1);
  final positions = <(int, int)>[];
  int idx = startIdx;
  for (int t = 0; t < totalSequenceFrames; t++) {
    positions.add(_outerPerimeter[_mod(idx, _outerPerimeter.length)]);
    idx += dir * (accel ? t + 1 : stepSize);
  }
  final dirLabel = dir == 1 ? 'clockwise' : 'counterclockwise';
  return _TrackSpec(
    positions,
    accel
        ? 'travels $dirLabel along the outer perimeter by +1, +2, +3, +4, +5 cells'
        : 'travels $dirLabel along the outer perimeter by $stepSize cell${stepSize > 1 ? 's' : ''}',
  );
}

_TrackSpec _buildInnerRingTrack(bool accel, [int? dirOpt]) {
  final int dir = dirOpt ?? _pick<int>([1, -1]);
  final startIdx = _randInt(0, _innerRing.length - 1);
  final positions = <(int, int)>[];
  int idx = startIdx;
  for (int t = 0; t < totalSequenceFrames; t++) {
    positions.add(_innerRing[_mod(idx, _innerRing.length)]);
    idx += dir * (accel ? t + 1 : 1);
  }
  final dirLabel = dir == 1 ? 'clockwise' : 'counterclockwise';
  return _TrackSpec(
    positions,
    accel
        ? 'moves $dirLabel around the center 2x2 cells by +1, +2, +3, ...'
        : 'cycles $dirLabel around the center 2x2 cells',
  );
}

_TrackSpec _buildFourDirectionCycleTrack() {
  final baseR = _randInt(0, 2);
  final baseC = _randInt(0, 2);
  final box = <(int, int)>[
    (baseR, baseC),
    (baseR, baseC + 1),
    (baseR + 1, baseC + 1),
    (baseR + 1, baseC),
  ];
  final dir = _pick([1, -1]);
  final start = _randInt(0, 3);
  final positions = <(int, int)>[];
  for (int t = 0; t < totalSequenceFrames; t++) {
    positions.add(box[_mod(start + dir * t, 4)]);
  }
  return _TrackSpec(
    positions,
    dir == 1
        ? 'steps 1 cell in a 4-direction clockwise cycle (right, down, left, up)'
        : 'steps 1 cell in a 4-direction counterclockwise cycle (down, right, up, left)',
  );
}

class _SimulatedActor {
  _SimulatedActor({
    required this.shape,
    required this.track,
    required this.color,
    required this.angle,
  });

  final MatrixShape shape;
  final _TrackSpec track;
  final _ColorSpec color;
  final _AngleSpec angle;
}

List<MatrixSpec>? _assembleFramesAndValidate(List<_SimulatedActor> actors) {
  final frames = <MatrixSpec>[];
  for (int t = 0; t < totalSequenceFrames; t++) {
    final figures = actors
        .map(
          (actor) => MatrixFigure(
            shape: actor.shape,
            color: actor.color.frames[t],
            row: actor.track.positions[t].$1,
            col: actor.track.positions[t].$2,
            angle: actor.angle.frames[t],
          ),
        )
        .toList();
    if (hasOverlap(figures)) return null;
    frames.add(MatrixSpec(figures: figures));
  }

  final f3Key = serializeMatrix(frames[3]);
  final f4Key = serializeMatrix(frames[4]);
  final f5Key = serializeMatrix(frames[5]);
  if (f4Key == f3Key || f5Key == f4Key) return null;
  return frames;
}

List<MatrixSpec> _buildPlausibleDistractors(
  List<MatrixSpec> frames,
  List<_SimulatedActor> actors,
  int targetFrameIdx,
) {
  final correct = frames[targetFrameIdx];
  final distractorKeys = <String>{serializeMatrix(correct)};
  final result = <MatrixSpec>[];

  void pushCandidate(List<MatrixFigure> figures) {
    if (hasOverlap(figures)) return;
    final spec = MatrixSpec(figures: figures);
    final key = serializeMatrix(spec);
    if (distractorKeys.add(key)) {
      result.add(spec);
    }
  }

  for (int aIdx = 0; aIdx < actors.length && result.length < 4; aIdx++) {
    final actor = actors[aIdx];
    final baseFigs = correct.figures;
    final cur = baseFigs[aIdx];

    final prevPos = actor.track.positions[targetFrameIdx - 1];
    if (prevPos.$1 != cur.row || prevPos.$2 != cur.col) {
      pushCandidate([
        for (int i = 0; i < baseFigs.length; i++)
          if (i == aIdx)
            MatrixFigure(
              shape: cur.shape,
              color: cur.color,
              row: prevPos.$1,
              col: prevPos.$2,
              angle: cur.angle,
            )
          else
            baseFigs[i],
      ]);
    }

    final neighbors = _shuffleCopy([
      (cur.row, cur.col + 1),
      (cur.row, cur.col - 1),
      (cur.row + 1, cur.col),
      (cur.row - 1, cur.col),
    ]);
    for (final (nr, nc) in neighbors) {
      if (nr >= 0 && nr < figureMatrixSize && nc >= 0 && nc < figureMatrixSize) {
        pushCandidate([
          for (int i = 0; i < baseFigs.length; i++)
            if (i == aIdx)
              MatrixFigure(
                shape: cur.shape,
                color: cur.color,
                row: nr,
                col: nc,
                angle: cur.angle,
              )
            else
              baseFigs[i],
        ]);
      }
    }

    if (directionalMatrixShapes.contains(cur.shape)) {
      for (final delta in [90, 270, 180]) {
        pushCandidate([
          for (int i = 0; i < baseFigs.length; i++)
            if (i == aIdx)
              MatrixFigure(
                shape: cur.shape,
                color: cur.color,
                row: cur.row,
                col: cur.col,
                angle: normalizeQuarterAngle(cur.angle + delta),
              )
            else
              baseFigs[i],
        ]);
      }
    }

    final cycleColors = actor.color.frames.toSet().toList();
    final candidateColors = cycleColors.length >= 2
        ? cycleColors
        : _chromaticColors.where((c) => c != cur.color).take(2).toList();
    for (final altColor in candidateColors) {
      if (altColor != cur.color) {
        pushCandidate([
          for (int i = 0; i < baseFigs.length; i++)
            if (i == aIdx)
              MatrixFigure(
                shape: cur.shape,
                color: altColor,
                row: cur.row,
                col: cur.col,
                angle: cur.angle,
              )
            else
              baseFigs[i],
        ]);
      }
    }
  }

  return _shuffleCopy(result).take(2).toList();
}

String _formatActorsExplanation(List<_SimulatedActor> actors) {
  final out = <String>[];
  for (int idx = 0; idx < actors.length; idx++) {
    final actor = actors[idx];
    final prefix = actors.length == 1
        ? 'The ${_shapeName(actor.shape)}'
        : 'Figure ${idx + 1} (${_shapeName(actor.shape)})';
    final parts = <String>[actor.track.summary];
    if (!actor.angle.summary.startsWith('keeps fixed')) {
      parts.add(actor.angle.summary);
    }
    parts.add(actor.color.summary);
    out.add('$prefix ${parts.join(', ')}.');
  }
  return out.join(' ');
}

GeneratedRuleOutput? _finalizeOutput(
  String family,
  String category,
  List<_SimulatedActor> actors,
) {
  final frames = _assembleFramesAndValidate(actors);
  if (frames == null) return null;

  final d1 = _buildPlausibleDistractors(frames, actors, 4);
  final d2 = _buildPlausibleDistractors(frames, actors, 5);
  if (d1.length < 2 || d2.length < 2) return null;

  return GeneratedRuleOutput(
    ruleFamily: family,
    category: category,
    frames: frames,
    image1Distractors: d1,
    image2Distractors: d2,
    explanation: _formatActorsExplanation(actors),
  );
}

final List<FigureRuleTemplate> figureRuleTemplates = [
  // EASY
  FigureRuleTemplate(
    family: 'easy-ortho-bounce',
    category: 'movement_bounce',
    difficulties: [StudyDifficulty.easy],
    build: (_) {
      final horizontal = _rng.nextBool();
      final shape = _pick(_allShapes);
      final track = horizontal
          ? _buildHorizontalBounceTrack(_randInt(0, 3), false, _pick([1, 2]))
          : _buildVerticalBounceTrack(_randInt(0, 3), false, _pick([1, 2]));
      final color = _buildColorPattern(_pick(['alt2', 'const']));
      final angle = _buildAnglePattern(
        shape,
        directionalMatrixShapes.contains(shape)
            ? _pick(['cw90', 'ccw90', 'const'])
            : 'const',
      );
      return _finalizeOutput('easy-ortho-bounce', 'movement_bounce', [
        _SimulatedActor(shape: shape, track: track, color: color, angle: angle),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'easy-diagonal-bounce',
    category: 'movement_bounce',
    difficulties: [StudyDifficulty.easy],
    build: (_) {
      final shape = _pick(directionalMatrixShapes);
      final track = _buildDiagonalBounceTrack(false);
      final color = _buildColorPattern(_pick(['const', 'alt2']));
      final angle = _buildAnglePattern(shape, _pick(['cw90', 'ccw90', 'flip180']));
      return _finalizeOutput('easy-diagonal-bounce', 'movement_bounce', [
        _SimulatedActor(shape: shape, track: track, color: color, angle: angle),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'easy-perimeter-walk',
    category: 'movement_perimeter',
    difficulties: [StudyDifficulty.easy],
    build: (_) {
      final shape = _pick(_allShapes);
      final track = _buildPerimeterTrack(false, _pick([1, 2]));
      final color = _buildColorPattern(_pick(['alt2', 'cycle3']));
      final angle = _buildAnglePattern(shape, 'const');
      return _finalizeOutput('easy-perimeter-walk', 'movement_perimeter', [
        _SimulatedActor(shape: shape, track: track, color: color, angle: angle),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'easy-four-direction-box',
    category: 'rotation',
    difficulties: [StudyDifficulty.easy],
    build: (_) {
      final shape = _pick(directionalMatrixShapes);
      final track = _buildFourDirectionCycleTrack();
      final color = _buildColorPattern(_pick(['alt2', 'cycle3']));
      final angle = _buildAnglePattern(shape, _pick(['cw90', 'ccw90']));
      return _finalizeOutput('easy-four-direction-box', 'rotation', [
        _SimulatedActor(shape: shape, track: track, color: color, angle: angle),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'easy-accel-single',
    category: 'acceleration',
    difficulties: [StudyDifficulty.easy],
    build: (_) {
      final shape = _pick(_allShapes);
      final track = _buildPerimeterTrack(true);
      final color = _buildColorPattern(_pick(['const', 'alt2']));
      final angle = _buildAnglePattern(shape, 'const');
      return _finalizeOutput('easy-accel-single', 'acceleration', [
        _SimulatedActor(shape: shape, track: track, color: color, angle: angle),
      ]);
    },
  ),

  // MEDIUM
  FigureRuleTemplate(
    family: 'med-two-ortho-cross',
    category: 'movement_bounce',
    difficulties: [StudyDifficulty.medium],
    build: (_) {
      final shapes = _shuffleCopy(_allShapes);
      final s1 = shapes[0];
      final s2 = shapes[1];
      final r1 = _randInt(0, 1);
      final r2 = _randInt(2, 3);
      return _finalizeOutput('med-two-ortho-cross', 'movement_bounce', [
        _SimulatedActor(
          shape: s1,
          track: _buildHorizontalBounceTrack(r1, false, _pick([1, 2])),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(s1, _pick(['cw90', 'const'])),
        ),
        _SimulatedActor(
          shape: s2,
          track: _buildHorizontalBounceTrack(r2, true),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(s2, _pick(['ccw90', 'flip180'])),
        ),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'med-perimeter-and-diagonal',
    category: 'movement_perimeter',
    difficulties: [StudyDifficulty.medium],
    build: (_) {
      final shapes = _shuffleCopy(directionalMatrixShapes);
      final s1 = shapes[0];
      final s2 = shapes[1];
      return _finalizeOutput('med-perimeter-and-diagonal', 'movement_perimeter', [
        _SimulatedActor(
          shape: s1,
          track: _buildPerimeterTrack(false, _pick([1, 2])),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(s1, _pick(['cw90', 'const'])),
        ),
        _SimulatedActor(
          shape: s2,
          track: _buildDiagonalBounceTrack(false),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(s2, _pick(['ccw90', 'cw90'])),
        ),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'med-three-figure-mixed',
    category: 'combined',
    difficulties: [StudyDifficulty.medium],
    build: (_) {
      final shapes = _shuffleCopy(_allShapes);
      return _finalizeOutput('med-three-figure-mixed', 'combined', [
        _SimulatedActor(
          shape: shapes[0],
          track: _buildPerimeterTrack(false, 1, 1),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(shapes[0], 'cw90'),
        ),
        _SimulatedActor(
          shape: shapes[1],
          track: _buildInnerRingTrack(false, -1),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(shapes[1], 'flip180'),
        ),
        _SimulatedActor(
          shape: shapes[2],
          track: _buildPerimeterTrack(false, 2, -1),
          color: _buildColorPattern('const'),
          angle: _buildAnglePattern(shapes[2], 'ccw90'),
        ),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'med-dual-accel',
    category: 'acceleration',
    difficulties: [StudyDifficulty.medium],
    build: (_) {
      final shapes = _shuffleCopy(directionalMatrixShapes);
      return _finalizeOutput('med-dual-accel', 'acceleration', [
        _SimulatedActor(
          shape: shapes[0],
          track: _buildPerimeterTrack(true),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(shapes[0], 'accel90'),
        ),
        _SimulatedActor(
          shape: shapes[1],
          track: _buildInnerRingTrack(false),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(shapes[1], 'cw90'),
        ),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'med-three-track-rows',
    category: 'color_cycle',
    difficulties: [StudyDifficulty.medium],
    build: (_) {
      final shapes = _shuffleCopy(_allShapes);
      final cols = _shuffleCopy([0, 1, 2, 3]);
      return _finalizeOutput('med-three-track-rows', 'color_cycle', [
        _SimulatedActor(
          shape: shapes[0],
          track: _buildVerticalBounceTrack(cols[0], false, 1),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(shapes[0], 'cw90'),
        ),
        _SimulatedActor(
          shape: shapes[1],
          track: _buildVerticalBounceTrack(cols[1], true),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(shapes[1], 'ccw90'),
        ),
        _SimulatedActor(
          shape: shapes[2],
          track: _buildVerticalBounceTrack(cols[2], false, 2),
          color: _buildColorPattern('const'),
          angle: _buildAnglePattern(shapes[2], 'flip180'),
        ),
      ]);
    },
  ),

  // HARD
  FigureRuleTemplate(
    family: 'hard-triple-accel-perimeter',
    category: 'acceleration',
    difficulties: [StudyDifficulty.hard],
    build: (_) {
      final shapes = _shuffleCopy(directionalMatrixShapes);
      return _finalizeOutput('hard-triple-accel-perimeter', 'acceleration', [
        _SimulatedActor(
          shape: shapes[0],
          track: _buildPerimeterTrack(true, 1, 1),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(shapes[0], 'accel90'),
        ),
        _SimulatedActor(
          shape: shapes[1],
          track: _buildInnerRingTrack(true, -1),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(shapes[1], 'ccw90'),
        ),
        _SimulatedActor(
          shape: shapes[2],
          track: _buildPerimeterTrack(false, 2, -1),
          color: _buildColorPattern('accel'),
          angle: _buildAnglePattern(shapes[2], 'cw90'),
        ),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'hard-quad-disjoint-tracks',
    category: 'combined',
    difficulties: [StudyDifficulty.hard],
    build: (_) {
      final s1 = _pick(directionalMatrixShapes);
      final s2 = _pick(directionalMatrixShapes.where((s) => s != s1).toList());
      final sym = _shuffleCopy(symmetricMatrixShapes);
      final rows = _pick([(0, 3), (1, 2)]);
      return _finalizeOutput('hard-quad-disjoint-tracks', 'combined', [
        _SimulatedActor(
          shape: s1,
          track: _buildHorizontalBounceTrack(rows.$1, true),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(s1, 'accel90'),
        ),
        _SimulatedActor(
          shape: s2,
          track: _buildHorizontalBounceTrack(rows.$2, false, 2),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(s2, 'ccw90'),
        ),
        _SimulatedActor(
          shape: sym[0],
          track: _buildPerimeterTrack(false, 1, 1),
          color: _buildColorPattern('accel'),
          angle: _buildAnglePattern(sym[0], 'const'),
        ),
        _SimulatedActor(
          shape: sym[1],
          track: _buildInnerRingTrack(false, 1),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(sym[1], 'const'),
        ),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'hard-quad-column-cascade',
    category: 'rotation',
    difficulties: [StudyDifficulty.hard],
    build: (_) {
      final shapes = _shuffleCopy(_allShapes);
      return _finalizeOutput('hard-quad-column-cascade', 'rotation', [
        _SimulatedActor(
          shape: shapes[0],
          track: _buildVerticalBounceTrack(0, true),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(shapes[0], 'cw90'),
        ),
        _SimulatedActor(
          shape: shapes[1],
          track: _buildVerticalBounceTrack(1, false, 2),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(shapes[1], 'accel90'),
        ),
        _SimulatedActor(
          shape: shapes[2],
          track: _buildVerticalBounceTrack(2, true),
          color: _buildColorPattern('accel'),
          angle: _buildAnglePattern(shapes[2], 'ccw90'),
        ),
        _SimulatedActor(
          shape: shapes[3],
          track: _buildVerticalBounceTrack(3, false, 1),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(shapes[3], 'flip180'),
        ),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'hard-triple-diagonal-accel',
    category: 'movement_bounce',
    difficulties: [StudyDifficulty.hard],
    build: (_) {
      final shapes = _shuffleCopy(directionalMatrixShapes);
      return _finalizeOutput('hard-triple-diagonal-accel', 'movement_bounce', [
        _SimulatedActor(
          shape: shapes[0],
          track: _buildDiagonalBounceTrack(true),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(shapes[0], 'accel90'),
        ),
        _SimulatedActor(
          shape: shapes[1],
          track: _buildPerimeterTrack(true, 1, -1),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(shapes[1], 'cw90'),
        ),
        _SimulatedActor(
          shape: shapes[2],
          track: _buildFourDirectionCycleTrack(),
          color: _buildColorPattern('accel'),
          angle: _buildAnglePattern(shapes[2], 'ccw90'),
        ),
      ]);
    },
  ),
  FigureRuleTemplate(
    family: 'hard-quad-perimeter-inner',
    category: 'movement_perimeter',
    difficulties: [StudyDifficulty.hard],
    build: (_) {
      final shapes = _shuffleCopy(_allShapes);
      return _finalizeOutput('hard-quad-perimeter-inner', 'movement_perimeter', [
        _SimulatedActor(
          shape: shapes[0],
          track: _buildPerimeterTrack(true, 1, 1),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(shapes[0], 'cw90'),
        ),
        _SimulatedActor(
          shape: shapes[1],
          track: _buildPerimeterTrack(false, 2, -1),
          color: _buildColorPattern('alt2'),
          angle: _buildAnglePattern(shapes[1], 'accel90'),
        ),
        _SimulatedActor(
          shape: shapes[2],
          track: _buildInnerRingTrack(true, 1),
          color: _buildColorPattern('accel'),
          angle: _buildAnglePattern(shapes[2], 'ccw90'),
        ),
        _SimulatedActor(
          shape: shapes[3],
          track: _buildInnerRingTrack(false, -1),
          color: _buildColorPattern('cycle3'),
          angle: _buildAnglePattern(shapes[3], 'flip180'),
        ),
      ]);
    },
  ),
];

bool isThreeOptionSetDistinct(MatrixSpec correct, List<MatrixSpec> options) {
  if (options.length != 3) return false;
  final serialized = options.map(serializeMatrix).toList();
  if (serialized.toSet().length != 3) return false;
  return serialized.contains(serializeMatrix(correct));
}
