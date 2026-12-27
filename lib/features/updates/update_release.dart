import '../../core/config/app_config.dart';

/// The manifest of the latest published release. GitHub redirects
/// `releases/latest/download/<asset>` to the asset of the release marked as
/// latest (drafts are never served).
final latestManifestUrl = Uri.parse(
  'https://github.com/$updatesRepo/releases/latest/download/latest.json',
);

final _semver = RegExp(r'^(\d{1,4})\.(\d{1,4})\.(\d{1,4})$');
final _sha256 = RegExp(r'^[0-9a-f]{64}$');

List<int>? _parts(String version) {
  final match = _semver.firstMatch(version.trim());
  if (match == null) return null;
  return [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
}

/// Negative, zero or positive as [a] is older, equal or newer than [b];
/// null when either is not `x.y.z`.
int? compareVersions(String a, String b) {
  final pa = _parts(a);
  final pb = _parts(b);
  if (pa == null || pb == null) return null;
  for (var i = 0; i < 3; i++) {
    if (pa[i] != pb[i]) return pa[i].compareTo(pb[i]);
  }
  return 0;
}

/// A release described by `latest.json`, written by Versioner.
class UpdateRelease {
  const UpdateRelease({
    required this.version,
    required this.notes,
    required this.apkUrl,
    required this.sha256,
    required this.size,
    this.publishedAt,
  });

  final String version;

  /// Markdown of the CHANGELOG section (`### Añadido`, `- …`).
  final String notes;
  final Uri apkUrl;

  /// Lowercase hex SHA-256 of the APK.
  final String sha256;

  /// Bytes of the APK.
  final int size;
  final DateTime? publishedAt;

  String get fileName => 'shudian-v$version.apk';

  /// The manifest, or null when it is not valid: an `x.y.z` version, an
  /// HTTPS APK link under [updatesRepo]'s releases, a SHA-256 and a size.
  static UpdateRelease? fromJson(Object? json) {
    if (json is! Map) return null;
    final apk = json['apk'];
    if (apk is! Map) return null;
    final version = '${json['version'] ?? ''}'.trim();
    final url = Uri.tryParse('${apk['url'] ?? ''}');
    final sha = '${apk['sha256'] ?? ''}'.trim().toLowerCase();
    final size = apk['size'] is int ? apk['size'] as int : 0;
    if (_parts(version) == null ||
        url == null ||
        !isReleaseAssetUrl(url) ||
        !_sha256.hasMatch(sha) ||
        size <= 0) {
      return null;
    }
    return UpdateRelease(
      version: version,
      notes: '${json['notes'] ?? ''}'.trim(),
      apkUrl: url,
      sha256: sha,
      size: size,
      publishedAt: DateTime.tryParse('${json['pubDate'] ?? ''}'),
    );
  }
}

/// `https://github.com/<updatesRepo>/releases/…`.
bool isReleaseAssetUrl(Uri url) =>
    url.isScheme('https') &&
    url.host == 'github.com' &&
    !url.hasPort &&
    url.path.startsWith('/$updatesRepo/releases/');

/// Hosts GitHub redirects release downloads to.
const _assetHosts = {
  'objects.githubusercontent.com',
  'release-assets.githubusercontent.com',
};

/// A URL the manifest or the APK may come from, redirects included.
bool isAllowedUpdateUrl(Uri url) =>
    isReleaseAssetUrl(url) ||
    (url.isScheme('https') && !url.hasPort && _assetHosts.contains(url.host));

/// One block of the release notes, for display.
sealed class NoteBlock {
  const NoteBlock(this.text);
  final String text;
}

class NoteHeading extends NoteBlock {
  const NoteHeading(super.text);
}

class NoteBullet extends NoteBlock {
  const NoteBullet(super.text);
}

class NoteParagraph extends NoteBlock {
  const NoteParagraph(super.text);
}

final _inlineMarks = RegExp(r'\*\*|`|__');
final _link = RegExp(r'\[([^\]]+)\]\([^)]*\)');

String _plain(String text) => text
    .replaceAllMapped(_link, (m) => m.group(1)!)
    .replaceAll(_inlineMarks, '');

/// The notes' Markdown as headings, bullets and paragraphs, without inline
/// marks.
List<NoteBlock> parseNotes(String markdown) {
  final blocks = <NoteBlock>[];
  for (final raw in markdown.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    if (line.startsWith('#')) {
      blocks.add(NoteHeading(_plain(line.replaceFirst(RegExp(r'^#+\s*'), ''))));
    } else if (line.startsWith('- ') || line.startsWith('* ')) {
      blocks.add(NoteBullet(_plain(line.substring(2).trim())));
    } else if (blocks.lastOrNull case final NoteBullet last
        when raw.startsWith(' ')) {
      blocks[blocks.length - 1] = NoteBullet('${last.text} ${_plain(line)}');
    } else {
      blocks.add(NoteParagraph(_plain(line)));
    }
  }
  return blocks;
}
