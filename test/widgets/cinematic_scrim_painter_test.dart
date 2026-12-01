import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flauncher/flauncher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Paints the scrims over a white picture at 1920x1080 and returns a red-channel reader.
Future<int Function(double x, double y)> _paintOverWhite(WidgetTester tester, CinematicScrimPainter painter) async {
  const size = Size(1920, 1080);
  late ByteData bytes;
  await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    painter.paint(canvas, size);
    final image = recorder.endRecording().toImageSync(size.width.toInt(), size.height.toInt());
    bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    image.dispose();
  });
  return (x, y) => bytes.getUint8(((y * size.height).floor().clamp(0, 1079) * 1920 + (x * size.width).floor().clamp(0, 1919)) * 4);
}

const _dimmed = 255 * (1 - kBackdropDim); // 102

void main() {
  testWidgets('the picture is darkened evenly: behind the hero text, the icons, the clock and the middle', (tester) async {
    final red = await _paintOverWhite(tester, const CinematicScrimPainter(bottom: false));
    for (final (x, y) in [(0.1, 0.4), (0.05, 0.04), (0.86, 0.06), (0.6, 0.4), (0.6, 0.9)]) {
      expect(red(x, y), closeTo(_dimmed, 2), reason: '($x, $y)');
    }
  });

  testWidgets('the bottom gradient darkens the dock area further, and nothing above the hero title', (tester) async {
    final red = await _paintOverWhite(tester, const CinematicScrimPainter());
    expect(red(0.6, 0.4), closeTo(_dimmed, 2));
    expect(red(0.6, 0.8), lessThanOrEqualTo(_dimmed * 0.5));
    expect(red(0.6, 0.999), lessThan(_dimmed * 0.35));
  });

  testWidgets('the live bottom layer adds only the gradient', (tester) async {
    final red = await _paintOverWhite(tester, const CinematicScrimPainter(dim: false));
    expect(red(0.6, 0.4), 255);
    expect(red(0.6, 0.999), lessThan(80));
  });
}
