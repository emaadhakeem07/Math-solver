import 'package:math_expressions/math_expressions.dart';

String clean(String text) {
    const lookalikes = {
    // operators
    '+': r'[t†]',
    '-': r'[_~−–—]',
    '/': r'[÷:∕⁄]',
    '*': r'[×·•∙]',
    '0': r'[OoQD]',
    '1': r'[|\\!iJIl\[\]]',
    '2': r'[Zz]',
    '4': r'[A]',
    '5': r'[Ss$]',
    '6': r'[Gb]',
    '7': r'[T]',
    '8': r'[B&g]',
    '9': r'[q]',
  };

  var s = text.replaceAll(' ', '').replaceAll('?', '');

  // Runs before toLowerCase: small t looks like +, capital T looks like 7
  lookalikes.forEach((correct, pattern) {
    s = s.replaceAll(RegExp(pattern), correct);
  });

  s = s.toLowerCase();

  s = s.replaceAll(RegExp(r'(?<=[0-9)])x(?=[0-9(])'), '*');
  s = s.replaceAllMapped(RegExp(r'([0-9x)])(?=[x(])'), (m) => '${m[1]}*');
  if (s.endsWith('=')) s = s.substring(0, s.length - 1);
  return s;
}

double _evaluate(String s, double x) {
  final exp = GrammarParser().parse(s);
  final context = ContextModel()..bindVariableName('x', Number(x));
  return RealEvaluator(context).evaluate(exp).toDouble();
}

String _format(double v) {
  if ((v - v.round()).abs() < 1e-9) return v.round().toString();
  return v.toStringAsFixed(4);
}

String solve(String text) {
  final s = clean(text);
  if (!RegExp(r'^[0-9x+\-*/^().=]+$').hasMatch(s)) {
    return 'Not a maths expression';
  }

  try {
    final sides = s.split('=');

    // Plain expression, e.g. 12*3
    if (sides.length == 1) {
      if (s.contains('x')) return 'Add "= something" to solve for x';
      final value = _evaluate(s, 0);
      return value.isFinite ? _format(value) : 'Undefined';
    }

    if (sides.length == 2) {
      double f(double x) => _evaluate(sides[0], x) - _evaluate(sides[1], x);
      final b = f(0);
      final a = f(1) - b;
      if ((f(2) - (2 * a + b)).abs() > 1e-9) {
        return 'Only linear equations are supported';
      }
      if (a.abs() < 1e-9) return 'No single solution';
      return 'x = ${_format(-b / a)}';
    }

    return 'Too many "=" signs';
  } catch (e) {
    return 'Could not read that expression';
  }
}