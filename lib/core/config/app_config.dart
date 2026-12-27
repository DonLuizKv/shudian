/// Installed version. Versioner rewrites this line on each release, so it
/// always matches `version:` in pubspec.yaml.
const String appVersion = '1.0.0';

/// Public repository whose GitHub releases carry the APK and `latest.json`
/// (Versioner's `releaseRepo` in Versioner/projects/shudian.yaml). The code
/// repository is private, and installed apps cannot read private releases.
const String updatesRepo = 'DonLuizKv/shudian-releases';
