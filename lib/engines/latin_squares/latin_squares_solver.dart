import 'latin_squares_types.dart';

const int totalLatinCells = latinGridSize * latinGridSize;
const int allMask = (1 << latinGridSize) - 1; // 31

final List<int> _popcount5 = List<int>.generate(32, (m) {
  int count = 0;
  for (int b = 0; b < latinGridSize; b++) {
    if ((m & (1 << b)) != 0) count++;
  }
  return count;
});

final List<int> _bitToIndex = () {
  final list = List<int>.filled(32, -1);
  for (int b = 0; b < latinGridSize; b++) {
    list[1 << b] = b;
  }
  return list;
}();

final List<List<int>> _units = () {
  final out = <List<int>>[];
  for (int r = 0; r < latinGridSize; r++) {
    out.add(List<int>.generate(latinGridSize, (c) => r * latinGridSize + c));
  }
  for (int c = 0; c < latinGridSize; c++) {
    out.add(List<int>.generate(latinGridSize, (r) => r * latinGridSize + c));
  }
  return out;
}();

int popcount5(int mask) => _popcount5[mask & allMask];

int singleBitToSymbol(int mask) => _bitToIndex[mask & allMask];

bool isValidCompleteLatinSquare(List<int> cells) {
  if (cells.length != totalLatinCells) return false;
  for (int r = 0; r < latinGridSize; r++) {
    int rowMask = 0;
    int colMask = 0;
    for (int c = 0; c < latinGridSize; c++) {
      final rv = cells[r * latinGridSize + c];
      final cv = cells[c * latinGridSize + r];
      if (rv < 0 || rv >= latinGridSize || cv < 0 || cv >= latinGridSize) {
        return false;
      }
      final rBit = 1 << rv;
      final cBit = 1 << cv;
      if ((rowMask & rBit) != 0 || (colMask & cBit) != 0) {
        return false;
      }
      rowMask |= rBit;
      colMask |= cBit;
    }
    if (rowMask != allMask || colMask != allMask) {
      return false;
    }
  }
  return true;
}

bool canCompleteWith(List<int> clues, int targetIdx, int forcedSymbol) {
  final grid = List<int>.filled(totalLatinCells, -1);
  final rowMask = List<int>.filled(latinGridSize, 0);
  final colMask = List<int>.filled(latinGridSize, 0);

  for (int i = 0; i < totalLatinCells; i++) {
    final val = i == targetIdx ? forcedSymbol : clues[i];
    grid[i] = val;
    if (val != -1) {
      final r = i ~/ latinGridSize;
      final c = i % latinGridSize;
      final bit = 1 << val;
      if ((rowMask[r] & bit) != 0 || (colMask[c] & bit) != 0) {
        return false;
      }
      rowMask[r] |= bit;
      colMask[c] |= bit;
    }
  }

  bool backtrack() {
    int bestIdx = -1;
    int bestCand = 0;
    int bestCount = latinGridSize + 1;

    for (int i = 0; i < totalLatinCells; i++) {
      if (grid[i] != -1) continue;
      final r = i ~/ latinGridSize;
      final c = i % latinGridSize;
      final cand = allMask & ~(rowMask[r] | colMask[c]);
      final cnt = _popcount5[cand];
      if (cnt == 0) return false;
      if (cnt < bestCount) {
        bestCount = cnt;
        bestIdx = i;
        bestCand = cand;
        if (cnt == 1) break;
      }
    }

    if (bestIdx == -1) return true;

    final r = bestIdx ~/ latinGridSize;
    final c = bestIdx % latinGridSize;

    for (int sym = 0; sym < latinGridSize; sym++) {
      final bit = 1 << sym;
      if ((bestCand & bit) == 0) continue;

      grid[bestIdx] = sym;
      rowMask[r] |= bit;
      colMask[c] |= bit;

      if (backtrack()) return true;

      grid[bestIdx] = -1;
      rowMask[r] &= ~bit;
      colMask[c] &= ~bit;
    }

    return false;
  }

  return backtrack();
}

bool isTargetUniquelyDetermined(
  List<int> clues,
  int targetIdx,
  int expectedAnswer,
) {
  if (clues[targetIdx] != -1) return false;
  if (!canCompleteWith(clues, targetIdx, expectedAnswer)) return false;

  for (int sym = 0; sym < latinGridSize; sym++) {
    if (sym == expectedAnswer) continue;
    if (canCompleteWith(clues, targetIdx, sym)) {
      return false;
    }
  }
  return true;
}

({int rowClues, int colClues}) getTargetRowColClueCounts(
  List<int> clues,
  int targetIdx,
) {
  final tr = targetIdx ~/ latinGridSize;
  final tc = targetIdx % latinGridSize;
  int rowClues = 0;
  int colClues = 0;
  for (int i = 0; i < latinGridSize; i++) {
    if (clues[tr * latinGridSize + i] != -1) rowClues++;
    if (clues[i * latinGridSize + tc] != -1) colClues++;
  }
  return (rowClues: rowClues, colClues: colClues);
}

class _DiscoveryRecord {
  _DiscoveryRecord({
    required this.idx,
    required this.sym,
    required this.reason,
    required this.deps,
  });

  final int idx;
  final int sym;
  final String reason;
  final List<int> deps;
}

PuzzleAnalysis analyzePuzzleDeduction(List<int> clues, int targetIdx) {
  final grid = List<int>.from(clues);
  final masks = List<int>.filled(totalLatinCells, 0);
  final rowUsed = List<int>.filled(latinGridSize, 0);
  final colUsed = List<int>.filled(latinGridSize, 0);

  int clueCount = 0;
  for (int i = 0; i < totalLatinCells; i++) {
    final val = grid[i];
    if (val != -1) {
      clueCount++;
      final r = i ~/ latinGridSize;
      final c = i % latinGridSize;
      rowUsed[r] |= 1 << val;
      colUsed[c] |= 1 << val;
      masks[i] = 1 << val;
    }
  }

  for (int i = 0; i < totalLatinCells; i++) {
    if (grid[i] == -1) {
      final r = i ~/ latinGridSize;
      final c = i % latinGridSize;
      masks[i] = allMask & ~(rowUsed[r] | colUsed[c]);
    }
  }

  final initialTargetCandidates = _popcount5[masks[targetIdx]];

  void placeSymbol(int idx, int sym) {
    grid[idx] = sym;
    final bit = 1 << sym;
    masks[idx] = bit;
    final r = idx ~/ latinGridSize;
    final c = idx % latinGridSize;
    rowUsed[r] |= bit;
    colUsed[c] |= bit;
    for (int k = 0; k < latinGridSize; k++) {
      final rowCell = r * latinGridSize + k;
      if (grid[rowCell] == -1) masks[rowCell] &= ~bit;
      final colCell = k * latinGridSize + c;
      if (grid[colCell] == -1) masks[colCell] &= ~bit;
    }
  }

  bool applySubsets() {
    bool changed = false;

    for (final unit in _units) {
      final unsolved = unit.where((idx) => grid[idx] == -1).toList();
      if (unsolved.length <= 2) continue;

      // Naked Pairs
      for (int a = 0; a < unsolved.length; a++) {
        final ia = unsolved[a];
        if (_popcount5[masks[ia]] != 2) continue;
        for (int b = a + 1; b < unsolved.length; b++) {
          final ib = unsolved[b];
          if (masks[ia] == masks[ib]) {
            final pairMask = masks[ia];
            for (final other in unsolved) {
              if (other == ia || other == ib) continue;
              if ((masks[other] & pairMask) != 0) {
                masks[other] &= ~pairMask;
                changed = true;
              }
            }
          }
        }
      }

      // Naked Triples
      if (unsolved.length >= 4) {
        for (int a = 0; a < unsolved.length; a++) {
          final ia = unsolved[a];
          if (_popcount5[masks[ia]] > 3 || masks[ia] == 0) continue;
          for (int b = a + 1; b < unsolved.length; b++) {
            final ib = unsolved[b];
            final ab = masks[ia] | masks[ib];
            if (_popcount5[ab] > 3 || masks[ib] == 0) continue;
            for (int c = b + 1; c < unsolved.length; c++) {
              final ic = unsolved[c];
              if (masks[ic] == 0) continue;
              final union = ab | masks[ic];
              if (_popcount5[union] == 3) {
                for (final other in unsolved) {
                  if (other == ia || other == ib || other == ic) continue;
                  if ((masks[other] & union) != 0) {
                    masks[other] &= ~union;
                    changed = true;
                  }
                }
              }
            }
          }
        }
      }

      // Hidden Pairs
      for (int s1 = 0; s1 < latinGridSize; s1++) {
        final b1 = 1 << s1;
        final pos1 = unsolved.where((idx) => (masks[idx] & b1) != 0).toList();
        if (pos1.length != 2) continue;
        for (int s2 = s1 + 1; s2 < latinGridSize; s2++) {
          final b2 = 1 << s2;
          final pos2 = unsolved.where((idx) => (masks[idx] & b2) != 0).toList();
          if (pos2.length == 2 && pos1[0] == pos2[0] && pos1[1] == pos2[1]) {
            final keepMask = b1 | b2;
            for (final idx in pos1) {
              if ((masks[idx] & ~keepMask) != 0) {
                masks[idx] &= keepMask;
                changed = true;
              }
            }
          }
        }
      }
    }

    return changed;
  }

  _DiscoveryRecord buildNakedSingleReason(int idx, int sym) {
    final r = idx ~/ latinGridSize;
    final c = idx % latinGridSize;
    final coord = formatCellCoordinate(r, c);
    final colLabel = latinColumnLabels[c];
    final rowLabel = latinRowLabels[r];
    final deps = <int>{};
    final rowSyms = <String>[];
    final colSyms = <String>[];

    for (int k = 0; k < latinGridSize; k++) {
      final rCell = r * latinGridSize + k;
      if (rCell != idx && grid[rCell] != -1) {
        rowSyms.add(latinSymbols[grid[rCell]]);
        if (clues[rCell] == -1) deps.add(rCell);
      }
      final cCell = k * latinGridSize + c;
      if (cCell != idx && grid[cCell] != -1) {
        colSyms.add(latinSymbols[grid[cCell]]);
        if (clues[cCell] == -1) deps.add(cCell);
      }
    }

    final parts = <String>[];
    if (rowSyms.isNotEmpty) {
      parts.add('row $rowLabel has ${rowSyms.join(', ')}');
    }
    if (colSyms.isNotEmpty) {
      parts.add('column $colLabel has ${colSyms.join(', ')}');
    }

    return _DiscoveryRecord(
      idx: idx,
      sym: sym,
      reason: 'Cell $coord: ${parts.join(' and ')}, leaving only ${latinSymbols[sym]}.',
      deps: deps.toList(),
    );
  }

  _DiscoveryRecord buildHiddenSingleReason(int idx, int sym, bool isRow) {
    final r = idx ~/ latinGridSize;
    final c = idx % latinGridSize;
    final coord = formatCellCoordinate(r, c);
    final colLabel = latinColumnLabels[c];
    final rowLabel = latinRowLabels[r];
    final symChar = latinSymbols[sym];
    final deps = <int>{};

    if (isRow) {
      final blockers = <String>[];
      for (int k = 0; k < latinGridSize; k++) {
        if (k == c) continue;
        final cell = r * latinGridSize + k;
        if (grid[cell] != -1) {
          if (clues[cell] == -1) deps.add(cell);
        } else {
          blockers.add(latinColumnLabels[k]);
          for (int rr = 0; rr < latinGridSize; rr++) {
            final colCell = rr * latinGridSize + k;
            if (grid[colCell] == sym && clues[colCell] == -1) {
              deps.add(colCell);
            }
          }
        }
      }
      final blockerNote = blockers.isNotEmpty
          ? ' (blocked in column${blockers.length == 1 ? '' : 's'} ${blockers.join(', ')})'
          : '';
      return _DiscoveryRecord(
        idx: idx,
        sym: sym,
        reason: 'In row $rowLabel, $symChar can only go in $coord$blockerNote.',
        deps: deps.toList(),
      );
    }

    final blockers = <String>[];
    for (int k = 0; k < latinGridSize; k++) {
      if (k == r) continue;
      final cell = k * latinGridSize + c;
      if (grid[cell] != -1) {
        if (clues[cell] == -1) deps.add(cell);
      } else {
        blockers.add(latinRowLabels[k]);
        for (int cc = 0; cc < latinGridSize; cc++) {
          final rowCell = k * latinGridSize + cc;
          if (grid[rowCell] == sym && clues[rowCell] == -1) {
            deps.add(rowCell);
          }
        }
      }
    }
    final blockerNote = blockers.isNotEmpty
        ? ' (blocked in row${blockers.length == 1 ? '' : 's'} ${blockers.join(', ')})'
        : '';
    return _DiscoveryRecord(
      idx: idx,
      sym: sym,
      reason: 'In column $colLabel, $symChar can only go in $coord$blockerNote.',
      deps: deps.toList(),
    );
  }

  int wavesToTarget = 0;
  int cellsSolvedBeforeTarget = 0;
  bool usedSubsets = false;
  DeductionMethod solvedBy = DeductionMethod.contradiction;
  final recordsByCell = <int, _DiscoveryRecord>{};
  final subsetNotes = <String>[];

  while (grid[targetIdx] == -1) {
    final waveDiscoveries = <int, _DiscoveryRecord>{};

    for (int i = 0; i < totalLatinCells; i++) {
      if (grid[i] != -1) continue;
      if (_popcount5[masks[i]] == 1) {
        waveDiscoveries[i] = buildNakedSingleReason(i, _bitToIndex[masks[i]]);
      }
    }

    for (int uIdx = 0; uIdx < _units.length; uIdx++) {
      final unit = _units[uIdx];
      final isRow = uIdx < latinGridSize;
      for (int sym = 0; sym < latinGridSize; sym++) {
        final bit = 1 << sym;
        bool alreadyPlaced = false;
        int foundIdx = -1;
        int count = 0;

        for (final idx in unit) {
          if (grid[idx] == sym) {
            alreadyPlaced = true;
            break;
          }
          if (grid[idx] == -1 && (masks[idx] & bit) != 0) {
            foundIdx = idx;
            count++;
            if (count > 1) break;
          }
        }

        if (!alreadyPlaced && count == 1 && foundIdx != -1) {
          waveDiscoveries.putIfAbsent(
            foundIdx,
            () => buildHiddenSingleReason(foundIdx, sym, isRow),
          );
        }
      }
    }

    if (waveDiscoveries.isNotEmpty) {
      wavesToTarget++;
      final targetRec = waveDiscoveries[targetIdx];
      if (targetRec != null) {
        recordsByCell[targetIdx] = targetRec;
        solvedBy = usedSubsets ? DeductionMethod.subsets : DeductionMethod.singles;
        break;
      }
      for (final entry in waveDiscoveries.entries) {
        if (grid[entry.key] == -1) {
          placeSymbol(entry.key, entry.value.sym);
          recordsByCell[entry.key] = entry.value;
          cellsSolvedBeforeTarget++;
        }
      }
      continue;
    }

    if (applySubsets()) {
      usedSubsets = true;
      if (subsetNotes.isEmpty) {
        subsetNotes.add(
          'After direct singles stall, eliminate candidates using naked/hidden pairs or triples within rows and columns.',
        );
      }
      continue;
    }

    solvedBy = DeductionMethod.contradiction;
    break;
  }

  final orderedSteps = <String>[];
  final visited = <int>{};

  void collectChain(int cellIdx) {
    if (visited.contains(cellIdx)) return;
    visited.add(cellIdx);
    final rec = recordsByCell[cellIdx];
    if (rec == null) return;
    for (final dep in rec.deps) {
      collectChain(dep);
    }
    orderedSteps.add(rec.reason);
  }

  if (recordsByCell.containsKey(targetIdx)) {
    if (usedSubsets && subsetNotes.isNotEmpty) {
      orderedSteps.addAll(subsetNotes);
    }
    collectChain(targetIdx);
  } else {
    for (final rec in recordsByCell.values) {
      orderedSteps.add(rec.reason);
    }
    if (usedSubsets && subsetNotes.isNotEmpty) {
      orderedSteps.addAll(subsetNotes);
    }
    final targetCoord = formatCellCoordinate(
      targetIdx ~/ latinGridSize,
      targetIdx % latinGridSize,
    );
    final cands = <int>[];
    for (int sym = 0; sym < latinGridSize; sym++) {
      if ((masks[targetIdx] & (1 << sym)) != 0) cands.add(sym);
    }
    final valid = cands.where((sym) => canCompleteWith(clues, targetIdx, sym)).toList();
    if (valid.length == 1) {
      final eliminated = cands
          .where((s) => s != valid[0])
          .map((s) => latinSymbols[s])
          .join(', ');
      orderedSteps.add(
        'By lookahead on $targetCoord: testing $eliminated leads to a row/column contradiction, leaving ${latinSymbols[valid[0]]} as the only valid symbol.',
      );
    }
  }

  return PuzzleAnalysis(
    clueCount: clueCount,
    initialTargetCandidates: initialTargetCandidates,
    wavesToTarget: wavesToTarget,
    cellsSolvedBeforeTarget: cellsSolvedBeforeTarget,
    deductionStepsToTarget: orderedSteps.length,
    usedSubsets: usedSubsets,
    solvedBy: solvedBy,
    steps: orderedSteps,
  );
}
