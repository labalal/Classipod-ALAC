import 'dart:io';

import 'package:classipod/core/repositories/library/external_artwork.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('external_artwork', () {
    late Directory tempDir;
    late File song;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('external_artwork');
      song = File('${tempDir.path}/song.m4a');
      await song.writeAsBytes(const [1, 2, 3]);
    });

    tearDown(() async {
      await tempDir.delete(recursive: true);
    });

    Future<File> writeArtwork(String name, {int size = 4}) {
      final file = File('${tempDir.path}/$name');
      return file.writeAsBytes(List<int>.filled(size, 7));
    }

    test('finds cover.jpg next to the audio file', () async {
      await writeArtwork('cover.jpg');

      final found = await findExternalArtwork(song);

      expect(found?.path, '${tempDir.path}/cover.jpg');
    });

    test('prefers cover over folder, and jpg over png', () async {
      await writeArtwork('folder.jpg');
      await writeArtwork('cover.png');
      await writeArtwork('cover.jpg');

      final found = await findExternalArtwork(song);

      expect(found?.path, '${tempDir.path}/cover.jpg');
    });

    test('matching is case-insensitive', () async {
      await writeArtwork('COVER.JPG');

      final found = await findExternalArtwork(song);

      expect(found?.path, '${tempDir.path}/COVER.JPG');
    });

    test('ignores unsupported names and directories', () async {
      await writeArtwork('cover.txt');
      await Directory('${tempDir.path}/folder.jpg').create();

      expect(await findExternalArtwork(song), isNull);
    });

    test('ignores artwork larger than the size cap', () async {
      final big = File('${tempDir.path}/cover.jpg');
      final raf = await big.open(mode: FileMode.write);
      await raf.truncate(maxExternalArtworkBytes + 1);
      await raf.close();

      expect(await findExternalArtwork(song), isNull);
    });

    test('returns null when there is no sidecar artwork', () async {
      expect(await findExternalArtwork(song), isNull);
    });
  });
}
