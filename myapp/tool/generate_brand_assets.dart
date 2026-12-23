// Generates the Eventora brand assets (icon + splash logo) into assets/branding/.
// Run from myapp/:  dart run tool/generate_brand_assets.dart
import 'dart:io';

import 'package:image/image.dart' as img;

const primary = (0x68, 0x28, 0xE8);
const secondary = (0x8B, 0x5C, 0xF6);
const mint = (0x20, 0xC9, 0x97);

void main() {
  Directory('assets/branding').createSync(recursive: true);

  _write('assets/branding/icon.png', _render(1024, background: true, markScale: 0.62));
  _write('assets/branding/icon_foreground.png', _render(1024, background: false, markScale: 0.52));
  _write('assets/branding/splash_logo.png', _render(768, background: false, markScale: 0.80));
  stdout.writeln('Brand assets generated in assets/branding/');
}

void _write(String path, img.Image image) {
  File(path).writeAsBytesSync(img.encodePng(image));
  stdout.writeln('  wrote $path (${image.width}x${image.height})');
}

img.Image _render(int size, {required bool background, required double markScale}) {
  final image = img.Image(size, size);

  if (background) {
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final t = ((x + y) / (2 * size)).clamp(0.0, 1.0);
        image.setPixelRgba(
          x,
          y,
          _lerp(primary.$1, secondary.$1, t),
          _lerp(primary.$2, secondary.$2, t),
          _lerp(primary.$3, secondary.$3, t),
          255,
        );
      }
    }
  }

  final white = img.getColor(255, 255, 255);
  final mintColor = img.getColor(mint.$1, mint.$2, mint.$3);

  // The mark is drawn in a 100x100 virtual box, then scaled.
  final s = size * markScale / 100.0;
  final ox = (size - 100 * s) / 2;
  final oy = (size - 100 * s) / 2;

  void bar(double x1, double y1, double x2, double y2) {
    img.fillRect(
      image,
      (ox + x1 * s).round(),
      (oy + y1 * s).round(),
      (ox + x2 * s).round(),
      (oy + y2 * s).round(),
      white,
    );
  }

  void cap(double cx, double cy, double r, [int? color]) {
    img.fillCircle(
      image,
      (ox + cx * s).round(),
      (oy + cy * s).round(),
      (r * s).round(),
      color ?? white,
    );
  }

  // "E" monogram built from rounded bars: a flag-like E for Eventora.
  const thickness = 13.0;
  const left = 22.0;
  const rightFull = 74.0;
  const rightMid = 60.0;
  const top = 18.0;
  const bottom = 82.0;
  const mid = 50.0;

  // vertical spine
  bar(left, top, left + thickness, bottom);
  cap(left + thickness / 2, top, thickness / 2);
  cap(left + thickness / 2, bottom, thickness / 2);

  // three horizontal arms
  bar(left, top, rightFull, top + thickness);
  cap(rightFull, top + thickness / 2, thickness / 2);
  bar(left, mid - thickness / 2, rightMid, mid + thickness / 2);
  cap(rightMid, mid, thickness / 2);
  bar(left, bottom - thickness, rightFull, bottom);
  cap(rightFull, bottom - thickness / 2, thickness / 2);

  // mint accent dot - "people connecting"
  cap(rightFull + 9, bottom - thickness / 2, 6, mintColor);

  return image;
}

int _lerp(int a, int b, double t) => (a + (b - a) * t).round();
