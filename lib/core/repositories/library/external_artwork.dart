import 'dart:io';

/// Base names (without extension) recognised as sidecar artwork
/// sitting next to an audio file, in priority order.
const List<String> externalArtworkBaseNames = [
  'cover',
  'folder',
  'front',
  'album',
];

/// Image extensions recognised for sidecar artwork, in priority
/// order.
const List<String> externalArtworkExtensions = [
  '.jpg',
  '.jpeg',
  '.png',
  '.webp',
];

/// Sidecar artwork larger than this is ignored, so a stray huge
/// image cannot bloat the artwork cache.
const int maxExternalArtworkBytes = 10 * 1024 * 1024;

/// Finds sidecar artwork for [audioFile] in the same directory:
/// `cover.jpg`, `folder.png`, `Front.webp`, and so on (matching is
/// case-insensitive). Returns the highest-priority candidate, or
/// null when there is none usable.
Future<File?> findExternalArtwork(File audioFile) async {
  final List<FileSystemEntity> entries;
  try {
    entries = await audioFile.parent.list().toList();
  } on FileSystemException {
    return null;
  }
  final byLowerName = <String, File>{};
  for (final entry in entries) {
    if (entry is File) {
      final name = entry.path.split(RegExp(r'[/\\]')).last;
      byLowerName[name.toLowerCase()] = entry;
    }
  }
  for (final baseName in externalArtworkBaseNames) {
    for (final extension in externalArtworkExtensions) {
      final candidate = byLowerName['$baseName$extension'];
      if (candidate != null && await _isUsableArtworkFile(candidate)) {
        return candidate;
      }
    }
  }
  return null;
}

Future<bool> _isUsableArtworkFile(File candidate) async {
  try {
    final stat = await candidate.stat();
    return stat.size > 0 && stat.size <= maxExternalArtworkBytes;
  } on FileSystemException {
    return false;
  }
}
