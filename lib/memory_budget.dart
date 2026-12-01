/*
 * FLauncher
 * Copyright (C) 2021  Étienne Fesser
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

/// Decoded images kept in Flutter's image cache. Images on screen stay alive whatever the limit;
/// this bounds the ones kept for later (the wallpaper behind the hero, tiles scrolled away). The
/// default is 100 MB, a large share of a 2 GB TV that also runs the streaming apps.
const int kImageCacheMaxBytes = 30 << 20;

/// Full-screen pictures (wallpaper, hero backdrop) are decoded and baked at most this many pixels
/// high, then stretched to the screen. They sit under a dark scrim, so the softness does not show,
/// and at 1280x720 each takes 3.7 MB instead of 8.3 MB at 1920x1080.
const int kBackdropMaxPixelHeight = 720;

/// Pixel size to decode or bake a full-screen picture at, for a [logical] screen at [dpr].
ui.Size backdropPixelSize(ui.Size logical, double dpr) {
  final scale = min(dpr, kBackdropMaxPixelHeight / logical.height);
  return ui.Size((logical.width * scale).roundToDouble(), (logical.height * scale).roundToDouble());
}

/// GPU resource cache, in full screens of RGBA pixels. Flutter's default is 12 screens (about
/// 100 MB at 1920x1080). A hero switch keeps two baked 720p backdrops (about 1.1 screens) and draws
/// full-screen fade layers at screen size on top; below that working set Skia frees and re-creates
/// the layers on every frame of the switch. The engine already empties this cache when the launcher
/// is hidden.
const int kGpuResourceCacheScreens = 4;

/// Smallest GPU resource cache, for a screen size that is not known yet.
const int kGpuResourceCacheMinBytes = 24 << 20;

int gpuResourceCacheBytes(ui.Size physicalScreen) =>
    max(kGpuResourceCacheMinBytes, (physicalScreen.width * physicalScreen.height * 4 * kGpuResourceCacheScreens).round());

/// Keeps the launcher's caches small: it stays in memory next to whatever the TV is playing.
Future<void> applyMemoryBudget(ui.Size physicalScreen) async {
  PaintingBinding.instance.imageCache.maximumSizeBytes = kImageCacheMaxBytes;
  try {
    await SystemChannels.skia.invokeMethod<void>('Skia.setResourceCacheMaxBytes', gpuResourceCacheBytes(physicalScreen));
  } on Exception {
    // Not every renderer takes the setting; the default stays.
  }
}
