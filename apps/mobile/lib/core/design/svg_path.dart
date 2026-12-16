import 'dart:ui';

/// Reads the absolute M, L, C and Z commands the FigCraft export uses.
Path svgPath(String data) {
  final path = Path();
  for (final command in RegExp('([MLCZ])([^MLCZ]*)').allMatches(data)) {
    final n = [
      for (final number in RegExp(r'-?[\d.]+').allMatches(command[2]!))
        double.parse(number[0]!),
    ];
    switch (command[1]) {
      case 'M':
        path.moveTo(n[0], n[1]);
      case 'L':
        path.lineTo(n[0], n[1]);
      case 'C':
        path.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
      default:
        path.close();
    }
  }
  return path;
}
