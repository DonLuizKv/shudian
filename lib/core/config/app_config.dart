/// Installed version. Versioner rewrites this line on each release, so it
/// always matches `version:` in pubspec.yaml.
const String appVersion = '2.0.0';

/// Public repository whose GitHub releases carry the APK and `latest.json`
/// (the `repo` of Versioner/projects/shudian.yaml). It must stay public:
/// installed apps cannot read the releases of a private one.
const String updatesRepo = 'DonLuizKv/shudian';
