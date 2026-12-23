// Generates platform launcher icons from assets/branding/icon.png.
// (flutter_launcher_icons 0.9.3 does not support the project's build.gradle.kts.)
// Run from myapp/:  dart run tool/generate_app_icons.dart
import 'dart:io';

import 'package:image/image.dart' as img;

const _androidSizes = {
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};

const _iosSizes = {
  'Icon-App-20x20@1x.png': 20,
  'Icon-App-20x20@2x.png': 40,
  'Icon-App-20x20@3x.png': 60,
  'Icon-App-29x29@1x.png': 29,
  'Icon-App-29x29@2x.png': 58,
  'Icon-App-29x29@3x.png': 87,
  'Icon-App-40x40@1x.png': 40,
  'Icon-App-40x40@2x.png': 80,
  'Icon-App-40x40@3x.png': 120,
  'Icon-App-60x60@2x.png': 120,
  'Icon-App-60x60@3x.png': 180,
  'Icon-App-76x76@1x.png': 76,
  'Icon-App-76x76@2x.png': 152,
  'Icon-App-83.5x83.5@2x.png': 167,
  'Icon-App-1024x1024@1x.png': 1024,
};

void main() {
  final icon = img.decodePng(
    File('assets/branding/icon.png').readAsBytesSync(),
  )!;
  final foreground = img.decodePng(
    File('assets/branding/icon_foreground.png').readAsBytesSync(),
  )!;

  void write(img.Image source, String path, int size) {
    final resized = img.copyResize(
      source,
      width: size,
      height: size,
      interpolation: img.Interpolation.cubic,
    );
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(img.encodePng(resized));
    stdout.writeln('  $path (${size}px)');
  }

  // --- Android legacy + adaptive icons ---
  for (final entry in _androidSizes.entries) {
    write(
      icon,
      'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
      entry.value,
    );
    write(
      foreground,
      'android/app/src/main/res/mipmap-${entry.key}/ic_launcher_foreground.png',
      (entry.value * 108 / 48).round(),
    );
  }
  File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml')
    ..createSync(recursive: true)
    ..writeAsStringSync('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
''');
  final colorsFile =
      File('android/app/src/main/res/values/colors.xml');
  if (!colorsFile.existsSync()) {
    colorsFile.writeAsStringSync('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#6828E8</color>
</resources>
''');
  }

  // --- iOS ---
  for (final entry in _iosSizes.entries) {
    write(
      icon,
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/${entry.key}',
      entry.value,
    );
  }

  // --- Web ---
  write(icon, 'web/icons/Icon-192.png', 192);
  write(icon, 'web/icons/Icon-512.png', 512);
  write(icon, 'web/favicon.png', 32);

  img.Image maskable(int size) {
    final out = img.Image(size, size);
    img.fill(out, img.getColor(0x68, 0x28, 0xE8));
    final inner = (size * 0.8).round();
    final scaled = img.copyResize(
      icon,
      width: inner,
      height: inner,
      interpolation: img.Interpolation.cubic,
    );
    img.copyInto(
      out,
      scaled,
      dstX: (size - inner) ~/ 2,
      dstY: (size - inner) ~/ 2,
    );
    return out;
  }

  File('web/icons/Icon-maskable-192.png')
      .writeAsBytesSync(img.encodePng(maskable(192)));
  File('web/icons/Icon-maskable-512.png')
      .writeAsBytesSync(img.encodePng(maskable(512)));

  stdout.writeln('Launcher icons generated for Android, iOS and web.');
}
