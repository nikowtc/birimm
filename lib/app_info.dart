/// Single source of truth for user-facing identity and version metadata.
///
/// Keep [version] and [buildNumber] in sync with `pubspec.yaml`. Flutter does
/// not expose the pubspec version at runtime without an extra package, so this
/// constant is the one place the UI reads it from.
abstract final class AppInfo {
  static const String appName = 'Birimm';
  static const String version = '2.0.0';
  static const String buildNumber = '1';
  static const String developer = 'nicatdev';
  static const String websiteUrl = 'https://nicat.dev';
  static const String repositoryUrl = 'https://github.com/nicatdev/birimm';

  static String get versionLabel => '$appName · $version';
}
