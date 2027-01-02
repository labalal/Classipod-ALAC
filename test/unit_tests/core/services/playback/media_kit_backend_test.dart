import 'package:classipod/core/services/playback/media_kit_backend.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('media_kit_backend', () {
    MediaKitBackendSelection select(
      TargetPlatform platform, {
      bool isWeb = false,
    }) {
      return mediaKitBackendForPlatform(platform: platform, isWeb: isWeb);
    }

    test('Android uses media_kit so ALAC .m4a files decode', () {
      final selection = select(TargetPlatform.android);

      expect(selection.android, isTrue);
      expect(selection.linux, isFalse);
      expect(selection.windows, isFalse);
      expect(selection.isEnabled, isTrue);
    });

    test('Windows and Linux keep their media_kit backends', () {
      final windows = select(TargetPlatform.windows);
      final linux = select(TargetPlatform.linux);

      expect(windows.windows, isTrue);
      expect(windows.isEnabled, isTrue);
      expect(linux.linux, isTrue);
      expect(linux.isEnabled, isTrue);
    });

    test('iOS and macOS keep native backends', () {
      for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
        final selection = select(platform);

        expect(selection.isEnabled, isFalse, reason: '$platform');
      }
    });

    test('web never uses media_kit', () {
      for (final platform in TargetPlatform.values) {
        final selection = select(platform, isWeb: true);

        expect(selection.isEnabled, isFalse, reason: '$platform');
      }
    });
  });
}
