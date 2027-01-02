import 'package:flutter/foundation.dart';

/// Which platforms should route `just_audio` through media_kit
/// (libmpv/FFmpeg).
///
/// Android needs it for Apple Lossless (ALAC) `.m4a` playback:
/// Android Media3 has no ALAC decoder, while libmpv decodes ALAC
/// (and the other supported formats) on Android. Windows and Linux
/// already used media_kit upstream. iOS/macOS keep their native
/// backends (AVFoundation decodes ALAC), and web keeps the browser
/// backend.
class MediaKitBackendSelection {
  const MediaKitBackendSelection({
    required this.android,
    required this.linux,
    required this.windows,
  });

  final bool android;
  final bool linux;
  final bool windows;

  /// Whether any platform is routed through media_kit.
  bool get isEnabled => android || linux || windows;
}

/// Picks the media_kit backend for [platform]. Pure and testable:
/// pass `defaultTargetPlatform` and `kIsWeb` from the app.
MediaKitBackendSelection mediaKitBackendForPlatform({
  required TargetPlatform platform,
  required bool isWeb,
}) {
  if (isWeb) {
    return const MediaKitBackendSelection(
      android: false,
      linux: false,
      windows: false,
    );
  }
  return MediaKitBackendSelection(
    android: platform == TargetPlatform.android,
    linux: platform == TargetPlatform.linux,
    windows: platform == TargetPlatform.windows,
  );
}
