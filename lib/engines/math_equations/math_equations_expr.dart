import 'math_equations_types.dart';

MathExpr c(int value) => MathExpr.constVal(value);
MathExpr v(String name) => MathExpr.varName(name);
MathExpr neg(MathExpr expr) => MathExpr.neg(expr);
MathExpr add(MathExpr left, MathExpr right) => MathExpr.add(left, right);
MathExpr sub(MathExpr left, MathExpr right) => MathExpr.sub(left, right);
MathExpr mul(MathExpr left, MathExpr right) => MathExpr.mul(left, right);
MathExpr div(MathExpr left, MathExpr right) => MathExpr.div(left, right);
MathExpr pow2(MathExpr expr) => MathExpr.pow2(expr);

bool _needsParens(MathExpr expr, MathExprKind parentKind, bool isRight) {
  if (expr.kind == MathExprKind.constVal ||
      expr.kind == MathExprKind.varName ||
      expr.kind == MathExprKind.pow2) {
    return false;
  }
  if (parentKind == MathExprKind.pow2) return true;
  if (parentKind == MathExprKind.mul) {
    return expr.kind == MathExprKind.add ||
        expr.kind == MathExprKind.sub ||
        expr.kind == MathExprKind.div;
  }
  if (parentKind == MathExprKind.div) {
    if (!isRight) {
      return expr.kind == MathExprKind.add || expr.kind == MathExprKind.sub;
    }
    return true;
  }
  if (parentKind == MathExprKind.sub && isRight) {
    return expr.kind == MathExprKind.add || expr.kind == MathExprKind.sub;
  }
  if (parentKind == MathExprKind.neg) {
    return expr.kind == MathExprKind.add || expr.kind == MathExprKind.sub;
  }
  return false;
}

String formatExpr(MathExpr expr) {
  switch (expr.kind) {
    case MathExprKind.constVal:
      final val = expr.value!;
      return val < 0 ? '−${val.abs()}' : '$val';
    case MathExprKind.varName:
      return expr.name!;
    case MathExprKind.neg:
      final inner = formatExpr(expr.expr!);
      return _needsParens(expr.expr!, MathExprKind.neg, false)
          ? '−($inner)'
          : '−$inner';
    case MathExprKind.add:
      final l = formatExpr(expr.left!);
      if (expr.right!.kind == MathExprKind.neg) {
        return '$l − ${formatExpr(expr.right!.expr!)}';
      }
      if (expr.right!.kind == MathExprKind.constVal &&
          expr.right!.value! < 0) {
        return '$l − ${expr.right!.value!.abs()}';
      }
      return '$l + ${formatExpr(expr.right!)}';
    case MathExprKind.sub:
      final l = formatExpr(expr.left!);
      final r = formatExpr(expr.right!);
      final rWrapped =
          _needsParens(expr.right!, MathExprKind.sub, true) ? '($r)' : r;
      return '$l − $rWrapped';
    case MathExprKind.mul:
      if (expr.left!.kind == MathExprKind.constVal &&
          (expr.right!.kind == MathExprKind.varName ||
              expr.right!.kind == MathExprKind.pow2 ||
              expr.right!.kind == MathExprKind.add ||
              expr.right!.kind == MathExprKind.sub)) {
        final coef = expr.left!.value!;
        final r = formatExpr(expr.right!);
        if (expr.right!.kind == MathExprKind.add ||
            expr.right!.kind == MathExprKind.sub) {
          if (coef == 1) return '($r)';
          if (coef == -1) return '−($r)';
          return '${formatExpr(c(coef))} × ($r)';
        }
        if (coef == 1) return r;
        if (coef == -1) return '−$r';
        return '${formatExpr(c(coef))} × $r';
      }
      final lRaw = formatExpr(expr.left!);
      final rRaw = formatExpr(expr.right!);
      final l =
          _needsParens(expr.left!, MathExprKind.mul, false) ? '($lRaw)' : lRaw;
      final r =
          _needsParens(expr.right!, MathExprKind.mul, true) ? '($rRaw)' : rRaw;
      return '$l × $r';
    case MathExprKind.div:
      final lRaw = formatExpr(expr.left!);
      final rRaw = formatExpr(expr.right!);
      final l =
          _needsParens(expr.left!, MathExprKind.div, false) ? '($lRaw)' : lRaw;
      final r =
          _needsParens(expr.right!, MathExprKind.div, true) ? '($rRaw)' : rRaw;
      return '$l ÷ $r';
    case MathExprKind.pow2:
      final inner = formatExpr(expr.expr!);
      return _needsParens(expr.expr!, MathExprKind.pow2, false)
          ? '($inner)²'
          : '$inner²';
  }
}

String formatEquation(MathEquation eq) =>
    '${formatExpr(eq.lhs)} = ${formatExpr(eq.rhs)}';

String serializeExpr(MathExpr expr) {
  switch (expr.kind) {
    case MathExprKind.constVal:
      return 'c(${expr.value})';
    case MathExprKind.varName:
      return 'v(${expr.name})';
    case MathExprKind.neg:
      return '-(${serializeExpr(expr.expr!)})';
    case MathExprKind.add:
      return '(${serializeExpr(expr.left!)}+${serializeExpr(expr.right!)})';
    case MathExprKind.sub:
      return '(${serializeExpr(expr.left!)}-${serializeExpr(expr.right!)})';
    case MathExprKind.mul:
      return '(${serializeExpr(expr.left!)}*${serializeExpr(expr.right!)})';
    case MathExprKind.div:
      return '(${serializeExpr(expr.left!)}/${serializeExpr(expr.right!)})';
    case MathExprKind.pow2:
      return '(${serializeExpr(expr.expr!)})^2';
  }
}

String serializeSystem(List<MathEquation> equations, MathExpr targetExpr) {
  final eqKeys = equations
      .map((e) => '${serializeExpr(e.lhs)}=${serializeExpr(e.rhs)}')
      .toList();
  return '${eqKeys.join(';')}|?=${serializeExpr(targetExpr)}';
}
