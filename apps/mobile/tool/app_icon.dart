import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/knot_art.dart';
import 'package:simpul/core/design/tokens.dart';

/// Draws the iPhone app icon (ADR-0066): `flutter test tool/app_icon.dart`.
void main() {
  testWidgets('app icon', (tester) async {
    const side = 1024.0;
    final knot = KnotPaths.round.getBounds();
    final recorder = PictureRecorder();
    Canvas(recorder)
      ..drawColor(Palet.amethyst500, BlendMode.src)
      ..translate(side / 2, side / 2)
      ..scale(side * 0.56 / knot.width)
      ..translate(-knot.center.dx, -knot.center.dy)
      ..drawPath(
        KnotPaths.round,
        Paint()
          ..color = Palet.putih
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeJoin = StrokeJoin.round,
      );
    final picture = recorder.endRecording();
    await tester.runAsync(() async {
      final image = await picture.toImage(side.toInt(), side.toInt());
      final png = await image.toByteData(format: ImageByteFormat.png);
      File(
        'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-1024.png',
      ).writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
