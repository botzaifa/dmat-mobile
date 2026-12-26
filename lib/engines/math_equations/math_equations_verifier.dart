import 'math_equations_types.dart';

class Fraction {
  const Fraction(this.num, this.den);
  final int num;
  final int den;

  bool get isZero => num == 0;

  @override
  bool operator ==(Object other) =>
      other is Fraction && num == other.num && den == other.den;

  @override
  int get hashCode => Object.hash(num, den);
}

int _gcd(int a, int b) {
  int x = a.abs();
  int y = b.abs();
  while (y != 0) {
    final t = y;
    y = x % y;
    x = t;
  }
  return x == 0 ? 1 : x;
}

Fraction frac(int num, [int den = 1]) {
  if (den == 0) throw ArgumentError('Division by zero in Fraction');
  if (num == 0) return const Fraction(0, 1);
  final sign = den < 0 ? -1 : 1;
  final n = num * sign;
  final d = den.abs();
  final g = _gcd(n, d);
  return Fraction(n ~/ g, d ~/ g);
}

Fraction fAdd(Fraction a, Fraction b) =>
    frac(a.num * b.den + b.num * a.den, a.den * b.den);

Fraction fSub(Fraction a, Fraction b) =>
    frac(a.num * b.den - b.num * a.den, a.den * b.den);

Fraction fMul(Fraction a, Fraction b) => frac(a.num * b.num, a.den * b.den);

Fraction? fDiv(Fraction a, Fraction b) {
  if (b.num == 0) return null;
  return frac(a.num * b.den, a.den * b.num);
}

Fraction fNeg(Fraction a) => Fraction(-a.num, a.den);

Fraction? evaluateExpr(MathExpr expr, Map<String, int> env) {
  switch (expr.kind) {
    case MathExprKind.constVal:
      return frac(expr.value!);
    case MathExprKind.varName:
      final val = env[expr.name!];
      return val == null ? null : frac(val);
    case MathExprKind.neg:
      final inner = evaluateExpr(expr.expr!, env);
      return inner == null ? null : fNeg(inner);
    case MathExprKind.add:
      final l = evaluateExpr(expr.left!, env);
      final r = evaluateExpr(expr.right!, env);
      return (l != null && r != null) ? fAdd(l, r) : null;
    case MathExprKind.sub:
      final l = evaluateExpr(expr.left!, env);
      final r = evaluateExpr(expr.right!, env);
      return (l != null && r != null) ? fSub(l, r) : null;
    case MathExprKind.mul:
      final l = evaluateExpr(expr.left!, env);
      final r = evaluateExpr(expr.right!, env);
      return (l != null && r != null) ? fMul(l, r) : null;
    case MathExprKind.div:
      final l = evaluateExpr(expr.left!, env);
      final r = evaluateExpr(expr.right!, env);
      return (l != null && r != null) ? fDiv(l, r) : null;
    case MathExprKind.pow2:
      final inner = evaluateExpr(expr.expr!, env);
      return inner == null ? null : fMul(inner, inner);
  }
}

class _LinearForm {
  _LinearForm(this.coeffs, this.constant);
  final List<Fraction> coeffs;
  Fraction constant;
}

_LinearForm _zeroLinear(int n) =>
    _LinearForm(List<Fraction>.filled(n, const Fraction(0, 1)), const Fraction(0, 1));

_LinearForm? _extractLinearForm(MathExpr expr, Map<String, int> varIndex) {
  final n = varIndex.length;
  switch (expr.kind) {
    case MathExprKind.constVal:
      final lf = _zeroLinear(n);
      lf.constant = frac(expr.value!);
      return lf;
    case MathExprKind.varName:
      final idx = varIndex[expr.name!];
      if (idx == null) return null;
      final lf = _zeroLinear(n);
      lf.coeffs[idx] = frac(1);
      return lf;
    case MathExprKind.neg:
      final inner = _extractLinearForm(expr.expr!, varIndex);
      if (inner == null) return null;
      return _LinearForm(
        inner.coeffs.map(fNeg).toList(),
        fNeg(inner.constant),
      );
    case MathExprKind.add:
      final l = _extractLinearForm(expr.left!, varIndex);
      final r = _extractLinearForm(expr.right!, varIndex);
      if (l == null || r == null) return null;
      return _LinearForm(
        List.generate(n, (i) => fAdd(l.coeffs[i], r.coeffs[i])),
        fAdd(l.constant, r.constant),
      );
    case MathExprKind.sub:
      final l = _extractLinearForm(expr.left!, varIndex);
      final r = _extractLinearForm(expr.right!, varIndex);
      if (l == null || r == null) return null;
      return _LinearForm(
        List.generate(n, (i) => fSub(l.coeffs[i], r.coeffs[i])),
        fSub(l.constant, r.constant),
      );
    case MathExprKind.mul:
      final l = _extractLinearForm(expr.left!, varIndex);
      final r = _extractLinearForm(expr.right!, varIndex);
      if (l == null || r == null) return null;
      final lIsConst = l.coeffs.every((c) => c.isZero);
      final rIsConst = r.coeffs.every((c) => c.isZero);
      if (!lIsConst && !rIsConst) return null;
      if (lIsConst) {
        return _LinearForm(
          r.coeffs.map((c) => fMul(l.constant, c)).toList(),
          fMul(l.constant, r.constant),
        );
      }
      return _LinearForm(
        l.coeffs.map((c) => fMul(r.constant, c)).toList(),
        fMul(l.constant, r.constant),
      );
    case MathExprKind.div:
      final l = _extractLinearForm(expr.left!, varIndex);
      final r = _extractLinearForm(expr.right!, varIndex);
      if (l == null || r == null) return null;
      final rIsConst = r.coeffs.every((c) => c.isZero);
      if (!rIsConst || r.constant.isZero) return null;
      final coeffs = <Fraction>[];
      for (final c in l.coeffs) {
        final q = fDiv(c, r.constant);
        if (q == null) return null;
        coeffs.add(q);
      }
      final constant = fDiv(l.constant, r.constant);
      if (constant == null) return null;
      return _LinearForm(coeffs, constant);
    case MathExprKind.pow2:
      return null;
  }
}

void _collectExprVars(MathExpr expr, Set<String> out) {
  switch (expr.kind) {
    case MathExprKind.constVal:
      return;
    case MathExprKind.varName:
      out.add(expr.name!);
      return;
    case MathExprKind.neg:
    case MathExprKind.pow2:
      _collectExprVars(expr.expr!, out);
      return;
    case MathExprKind.add:
    case MathExprKind.sub:
    case MathExprKind.mul:
    case MathExprKind.div:
      _collectExprVars(expr.left!, out);
      _collectExprVars(expr.right!, out);
      return;
  }
}

class VerificationResult {
  const VerificationResult({
    required this.valid,
    required this.method,
    this.reason,
  });

  final bool valid;
  final String method;
  final String? reason;
}

VerificationResult verifyQuestionIndependently({
  required List<String> variables,
  required List<MathEquation> equations,
  required MathExpr targetExpr,
  required int expectedValue,
  Map<String, int>? expectedAssignment,
  required bool positiveIntegersOnly,
}) {
  if (expectedAssignment != null) {
    for (final varName in variables) {
      final val = expectedAssignment[varName];
      if (val == null) {
        return VerificationResult(
          valid: false,
          method: 'failed',
          reason: 'Invalid variable $varName',
        );
      }
      if (positiveIntegersOnly && val <= 0) {
        return VerificationResult(
          valid: false,
          method: 'failed',
          reason: 'Expected positive integer for $varName, got $val',
        );
      }
    }
    for (final eq in equations) {
      final l = evaluateExpr(eq.lhs, expectedAssignment);
      final r = evaluateExpr(eq.rhs, expectedAssignment);
      if (l == null || r == null || l != r) {
        return const VerificationResult(
          valid: false,
          method: 'failed',
          reason: 'Equation failed substitution',
        );
      }
    }
    final targetEval = evaluateExpr(targetExpr, expectedAssignment);
    if (targetEval == null || targetEval != frac(expectedValue)) {
      return const VerificationResult(
        valid: false,
        method: 'failed',
        reason: 'Target evaluation mismatch',
      );
    }
  }

  final varIndex = <String, int>{
    for (int i = 0; i < variables.length; i++) variables[i]: i,
  };
  final n = variables.length;

  final matrix = <List<Fraction>>[];
  bool allLinear = true;

  for (final eq in equations) {
    final l = _extractLinearForm(eq.lhs, varIndex);
    final r = _extractLinearForm(eq.rhs, varIndex);
    if (l == null || r == null) {
      allLinear = false;
      break;
    }
    final row = List<Fraction>.generate(n, (i) => fSub(l.coeffs[i], r.coeffs[i]));
    row.add(fSub(r.constant, l.constant));
    matrix.add(row);
  }

  if (allLinear) {
    final m = matrix.length;
    final pivotRowForCol = <int, int>{};
    int r = 0;

    for (int col = 0; col < n && r < m; col++) {
      int pivot = -1;
      for (int i = r; i < m; i++) {
        if (!matrix[i][col].isZero) {
          pivot = i;
          break;
        }
      }
      if (pivot == -1) continue;

      final tmp = matrix[r];
      matrix[r] = matrix[pivot];
      matrix[pivot] = tmp;

      final divBy = matrix[r][col];
      for (int j = col; j <= n; j++) {
        matrix[r][j] = fDiv(matrix[r][j], divBy)!;
      }

      for (int i = 0; i < m; i++) {
        if (i == r || matrix[i][col].isZero) continue;
        final factor = matrix[i][col];
        for (int j = col; j <= n; j++) {
          matrix[i][j] = fSub(matrix[i][j], fMul(factor, matrix[r][j]));
        }
      }

      pivotRowForCol[col] = r;
      r++;
    }

    for (int i = 0; i < m; i++) {
      final allZeroVars = matrix[i].sublist(0, n).every((c) => c.isZero);
      if (allZeroVars && !matrix[i][n].isZero) {
        return const VerificationResult(
          valid: false,
          method: 'failed',
          reason: 'Inconsistent linear system',
        );
      }
    }

    final targetLinear = _extractLinearForm(targetExpr, varIndex);
    if (targetLinear != null) {
      final rem = List<Fraction>.from(targetLinear.coeffs);
      var val = targetLinear.constant;

      for (final entry in pivotRowForCol.entries) {
        final col = entry.key;
        final pRow = entry.value;
        final weight = rem[col];
        if (!weight.isZero) {
          val = fAdd(val, fMul(weight, matrix[pRow][n]));
          for (int j = 0; j < n; j++) {
            rem[j] = fSub(rem[j], fMul(weight, matrix[pRow][j]));
          }
        }
      }

      final uniquelyDetermined = rem.every((c) => c.isZero);
      if (!uniquelyDetermined) {
        return const VerificationResult(
          valid: false,
          method: 'failed',
          reason: 'Target expression is not uniquely determined by linear system',
        );
      }
      if (val != frac(expectedValue)) {
        return VerificationResult(
          valid: false,
          method: 'failed',
          reason: 'RREF got ${val.num}/${val.den}, expected $expectedValue',
        );
      }
      if (positiveIntegersOnly && pivotRowForCol.length == n) {
        for (int col = 0; col < n; col++) {
          final pRow = pivotRowForCol[col]!;
          final v = matrix[pRow][n];
          if (v.den != 1 || v.num < 1 || v.num > 20) {
            return VerificationResult(
              valid: false,
              method: 'failed',
              reason: 'Solved ${variables[col]} outside integer range 1..20',
            );
          }
        }
      }
      return const VerificationResult(valid: true, method: 'linear_rref');
    }

    if (pivotRowForCol.length == n) {
      final solvedEnv = <String, int>{};
      for (int col = 0; col < n; col++) {
        final pRow = pivotRowForCol[col]!;
        final v = matrix[pRow][n];
        if (v.den != 1) {
          return const VerificationResult(
            valid: false,
            method: 'failed',
            reason: 'Non-integer variable in linear RREF',
          );
        }
        if (positiveIntegersOnly && (v.num < 1 || v.num > 20)) {
          return VerificationResult(
            valid: false,
            method: 'failed',
            reason: 'Variable ${variables[col]}=${v.num} outside [1..20]',
          );
        }
        solvedEnv[variables[col]] = v.num;
      }
      final targetVal = evaluateExpr(targetExpr, solvedEnv);
      if (targetVal == null || targetVal != frac(expectedValue)) {
        return const VerificationResult(
          valid: false,
          method: 'failed',
          reason: 'Full-rank nonlinear target mismatch',
        );
      }
      return const VerificationResult(valid: true, method: 'linear_rref');
    }
  }

  final eqMetadata = equations.map((eq) {
    final vars = <String>{};
    _collectExprVars(eq.lhs, vars);
    _collectExprVars(eq.rhs, vars);
    return (eq: eq, vars: vars.toList());
  }).toList();

  final minBound = positiveIntegersOnly ? 1 : -40;
  final maxBound = positiveIntegersOnly ? 20 : 40;
  final effectiveMin = (n >= 3 && !positiveIntegersOnly) ? -25 : minBound;
  final effectiveMax = (n >= 3 && !positiveIntegersOnly) ? 25 : maxBound;

  final env = <String, int>{};
  final assigned = <String>{};
  final targetValuesFound = <String>{};
  int solutionCount = 0;

  bool search(int idx) {
    if (idx == n) {
      final targetVal = evaluateExpr(targetExpr, env);
      if (targetVal == null) return true;
      solutionCount++;
      targetValuesFound.add('${targetVal.num}/${targetVal.den}');
      if (targetValuesFound.length > 1) return false;
      return true;
    }

    final varName = variables[idx];
    assigned.add(varName);

    final readyEqs = eqMetadata
        .where(
          (meta) =>
              meta.vars.contains(varName) &&
              meta.vars.every(assigned.contains),
        )
        .toList();

    for (int val = effectiveMin; val <= effectiveMax; val++) {
      env[varName] = val;
      bool ok = true;
      for (final meta in readyEqs) {
        final l = evaluateExpr(meta.eq.lhs, env);
        final r = evaluateExpr(meta.eq.rhs, env);
        if (l == null || r == null || l != r) {
          ok = false;
          break;
        }
      }
      if (!ok) continue;
      if (!search(idx + 1)) return false;
    }

    env.remove(varName);
    assigned.remove(varName);
    return true;
  }

  final unambiguous = search(0);
  if (!unambiguous || targetValuesFound.length != 1 || solutionCount == 0) {
    return VerificationResult(
      valid: false,
      method: 'failed',
      reason:
          'Nonlinear uniqueness check failed (solutions=$solutionCount, distinctTargets=${targetValuesFound.length})',
    );
  }

  final onlyVal = targetValuesFound.first;
  final expectedKey = '$expectedValue/1';
  if (onlyVal != expectedKey) {
    return VerificationResult(
      valid: false,
      method: 'failed',
      reason: 'Nonlinear solver found $onlyVal, expected $expectedKey',
    );
  }

  return const VerificationResult(valid: true, method: 'bounded_nonlinear');
}
