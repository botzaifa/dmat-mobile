import 'dart:math';

import '../../models/platform_module.dart';
import 'latin_squares_solver.dart';
import 'latin_squares_types.dart';

final _rng = Random();

List<T> _shuffleInPlace<T>(List<T> arr) {
  for (int i = arr.length - 1; i > 0; i--) {
    final j = _rng.nextInt(i + 1);
    final tmp = arr[i];
    arr[i] = arr[j];
    arr[j] = tmp;
  }
  return arr;
}

List<int> generateCompleteLatinSquare() {
  final grid = List<int>.filled(totalLatinCells, -1);
  final rowMask = List<int>.filled(latinGridSize, 0);
  final colMask = List<int>.filled(latinGridSize, 0);

  final firstRow = _shuffleInPlace([0, 1, 2, 3, 4]);
  for (int c = 0; c < latinGridSize; c++) {
    final val = firstRow[c];
    grid[c] = val;
    rowMask[0] |= 1 << val;
    colMask[c] |= 1 << val;
  }

  bool fill(int idx) {
    if (idx == totalLatinCells) return true;
    final r = idx ~/ latinGridSize;
    final c = idx % latinGridSize;
    final used = rowMask[r] | colMask[c];

    final candidates = <int>[];
    for (int sym = 0; sym < latinGridSize; sym++) {
      if ((used & (1 << sym)) == 0) {
        candidates.add(sym);
      }
    }
    _shuffleInPlace(candidates);

    for (final sym in candidates) {
      final bit = 1 << sym;
      grid[idx] = sym;
      rowMask[r] |= bit;
      colMask[c] |= bit;
      if (fill(idx + 1)) return true;
      grid[idx] = -1;
      rowMask[r] &= ~bit;
      colMask[c] &= ~bit;
    }

    return false;
  }

  fill(latinGridSize);

  final rowPerm = _shuffleInPlace([0, 1, 2, 3, 4]);
  final colPerm = _shuffleInPlace([0, 1, 2, 3, 4]);
  final symPerm = _shuffleInPlace([0, 1, 2, 3, 4]);

  final result = List<int>.filled(totalLatinCells, 0);
  for (int r = 0; r < latinGridSize; r++) {
    for (int c = 0; c < latinGridSize; c++) {
      result[r * latinGridSize + c] =
          symPerm[grid[rowPerm[r] * latinGridSize + colPerm[c]]];
    }
  }
  return result;
}

String buildPuzzleSignature(List<int> clues, int targetIdx) {
  final sb = StringBuffer();
  for (int i = 0; i < totalLatinCells; i++) {
    if (i == targetIdx) {
      sb.write('?');
    } else if (clues[i] == -1) {
      sb.write('.');
    } else {
      sb.write(latinSymbols[clues[i]]);
    }
  }
  return sb.toString();
}

bool matchesLatinDifficulty(
  List<int> clues,
  int targetIdx,
  PuzzleAnalysis analysis,
  StudyDifficulty difficulty,
) {
  final counts = getTargetRowColClueCounts(clues, targetIdx);

  if (difficulty == StudyDifficulty.easy) {
    return analysis.clueCount >= 10 &&
        analysis.clueCount <= 12 &&
        analysis.solvedBy == DeductionMethod.singles &&
        analysis.deductionStepsToTarget >= 1 &&
        analysis.deductionStepsToTarget <= 2 &&
        analysis.wavesToTarget <= 2 &&
        counts.rowClues < 4 &&
        counts.colClues < 4;
  }

  if (difficulty == StudyDifficulty.medium) {
    return analysis.clueCount >= 9 &&
        analysis.clueCount <= 11 &&
        analysis.initialTargetCandidates >= 2 &&
        analysis.solvedBy != DeductionMethod.contradiction &&
        analysis.wavesToTarget >= 2 &&
        analysis.deductionStepsToTarget >= 3 &&
        analysis.deductionStepsToTarget <= 5;
  }

  return analysis.clueCount >= 8 &&
      analysis.clueCount <= 11 &&
      analysis.initialTargetCandidates >= 3 &&
      (analysis.solvedBy == DeductionMethod.contradiction ||
          (analysis.solvedBy == DeductionMethod.subsets &&
              analysis.deductionStepsToTarget >= 4) ||
          (analysis.deductionStepsToTarget >= 5 &&
              analysis.wavesToTarget >= 3));
}

LatinSquarePuzzle _toPuzzleObject(
  List<int> clues,
  List<int> solution,
  int targetIdx,
  StudyDifficulty difficulty,
  PuzzleAnalysis analysis,
) {
  final grid = <List<String?>>[];
  final solGrid = <List<String>>[];

  for (int r = 0; r < latinGridSize; r++) {
    final row = <String?>[];
    final solRow = <String>[];
    for (int c = 0; c < latinGridSize; c++) {
      final idx = r * latinGridSize + c;
      final clueVal = clues[idx];
      row.add(clueVal == -1 ? null : latinSymbols[clueVal]);
      solRow.add(latinSymbols[solution[idx]]);
    }
    grid.add(row);
    solGrid.add(solRow);
  }

  final target = LatinTarget(
    row: targetIdx ~/ latinGridSize,
    col: targetIdx % latinGridSize,
  );
  final answer = latinSymbols[solution[targetIdx]];
  final signature = buildPuzzleSignature(clues, targetIdx);

  return LatinSquarePuzzle(
    id: '${difficulty.id}-$signature',
    signature: signature,
    difficulty: difficulty,
    grid: grid,
    solution: solGrid,
    target: target,
    answer: answer,
    analysis: analysis,
  );
}

LatinSquarePuzzle generateLatinSquarePuzzle({
  required StudyDifficulty difficulty,
  Set<String>? excludeSignatures,
  int? preferredTargetIdx,
  int maxAttempts = 320,
}) {
  ({
    List<int> clues,
    List<int> solution,
    int targetIdx,
    PuzzleAnalysis analysis,
  })? fallbackCandidate;

  for (int attempt = 0; attempt < maxAttempts; attempt++) {
    final solution = generateCompleteLatinSquare();
    final targetIdx = (preferredTargetIdx != null && attempt < 15)
        ? preferredTargetIdx
        : _rng.nextInt(totalLatinCells);

    final clues = List<int>.from(solution);
    clues[targetIdx] = -1;

    final removalOrder = <int>[];
    for (int i = 0; i < totalLatinCells; i++) {
      if (i != targetIdx) removalOrder.add(i);
    }
    _shuffleInPlace(removalOrder);

    final expectedAnswer = solution[targetIdx];
    int clueCount = totalLatinCells - 1;
    final minClues = difficulty == StudyDifficulty.easy
        ? 10
        : difficulty == StudyDifficulty.medium
            ? 9
            : 8;

    final snapshots =
        <({List<int> clues, PuzzleAnalysis analysis})>[];

    for (final cellIdx in removalOrder) {
      if (clueCount <= minClues) break;

      final saved = clues[cellIdx];
      clues[cellIdx] = -1;

      if (isTargetUniquelyDetermined(clues, targetIdx, expectedAnswer)) {
        clueCount--;
        final maxRange = difficulty == StudyDifficulty.easy ? 12 : 11;

        if (clueCount <= maxRange) {
          final analysis = analyzePuzzleDeduction(clues, targetIdx);
          if (matchesLatinDifficulty(clues, targetIdx, analysis, difficulty)) {
            final sig = buildPuzzleSignature(clues, targetIdx);
            if (excludeSignatures == null || !excludeSignatures.contains(sig)) {
              snapshots.add((clues: List<int>.from(clues), analysis: analysis));
              if (difficulty == StudyDifficulty.easy && clueCount <= 10) break;
              if (difficulty == StudyDifficulty.medium && clueCount <= 9) break;
            }
          }
        }
      } else {
        clues[cellIdx] = saved;
      }
    }

    if (snapshots.isNotEmpty) {
      final chosen = snapshots[_rng.nextInt(snapshots.length)];
      return _toPuzzleObject(
        chosen.clues,
        solution,
        targetIdx,
        difficulty,
        chosen.analysis,
      );
    }

    if (fallbackCandidate == null) {
      final sig = buildPuzzleSignature(clues, targetIdx);
      if (excludeSignatures == null || !excludeSignatures.contains(sig)) {
        final analysis = analyzePuzzleDeduction(clues, targetIdx);
        if (isTargetUniquelyDetermined(clues, targetIdx, expectedAnswer)) {
          fallbackCandidate = (
            clues: clues,
            solution: solution,
            targetIdx: targetIdx,
            analysis: analysis,
          );
        }
      }
    }
  }

  if (fallbackCandidate != null) {
    return _toPuzzleObject(
      fallbackCandidate.clues,
      fallbackCandidate.solution,
      fallbackCandidate.targetIdx,
      difficulty,
      fallbackCandidate.analysis,
    );
  }

  final solution = generateCompleteLatinSquare();
  final targetIdx = _rng.nextInt(totalLatinCells);
  final clues = List<int>.from(solution);
  clues[targetIdx] = -1;
  final order = _shuffleInPlace(
    List<int>.generate(totalLatinCells, (i) => i)
        .where((i) => i != targetIdx)
        .toList(),
  );
  int count = totalLatinCells - 1;
  final targetMin = difficulty == StudyDifficulty.easy
      ? 11
      : difficulty == StudyDifficulty.medium
          ? 8
          : 6;
  for (final idx in order) {
    if (count <= targetMin) break;
    final saved = clues[idx];
    clues[idx] = -1;
    if (isTargetUniquelyDetermined(clues, targetIdx, solution[targetIdx])) {
      count--;
    } else {
      clues[idx] = saved;
    }
  }
  final analysis = analyzePuzzleDeduction(clues, targetIdx);
  return _toPuzzleObject(clues, solution, targetIdx, difficulty, analysis);
}

List<LatinSquarePuzzle> generateLatinSessionPuzzles(
  StudyDifficulty difficulty, {
  Set<String> seenSignatures = const {},
  int count = latinQuestionsPerSession,
}) {
  final sessionSeen = Set<String>.from(seenSignatures);
  final puzzles = <LatinSquarePuzzle>[];
  final cellPool = _shuffleInPlace(List<int>.generate(totalLatinCells, (i) => i));

  for (int i = 0; i < count; i++) {
    final preferredTargetIdx = cellPool[i % cellPool.length];
    final puzzle = generateLatinSquarePuzzle(
      difficulty: difficulty,
      excludeSignatures: sessionSeen,
      preferredTargetIdx: preferredTargetIdx,
    );

    final flatSolution = puzzle.solution
        .expand((row) => row)
        .map((s) => latinSymbols.indexOf(s))
        .toList();
    final flatClues = puzzle.grid
        .expand((row) => row)
        .map((s) => s == null ? -1 : latinSymbols.indexOf(s))
        .toList();
    final targetIdx = puzzle.target.row * latinGridSize + puzzle.target.col;
    final expected = latinSymbols.indexOf(puzzle.answer);

    if (!isValidCompleteLatinSquare(flatSolution) ||
        !isTargetUniquelyDetermined(flatClues, targetIdx, expected)) {
      i--;
      continue;
    }

    sessionSeen.add(puzzle.signature);
    puzzles.add(
      LatinSquarePuzzle(
        id: 'q${i + 1}-${puzzle.signature}',
        signature: puzzle.signature,
        difficulty: puzzle.difficulty,
        grid: puzzle.grid,
        solution: puzzle.solution,
        target: puzzle.target,
        answer: puzzle.answer,
        analysis: puzzle.analysis,
      ),
    );
  }

  return puzzles;
}
