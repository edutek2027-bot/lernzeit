/// Build-time configuration.
class AppConfig {
  /// Where the founder publishes new content (`content/` in the repository).
  /// `HEAD` follows the repository's default branch. Override for a staging
  /// server with `--dart-define=LERNZEIT_CONTENT_URL=https://…/content/`.
  static const contentBaseUrl = String.fromEnvironment(
    'LERNZEIT_CONTENT_URL',
    defaultValue: 'https://raw.githubusercontent.com/edutek2027-bot/lernzeit/HEAD/content/',
  );

  /// Highest content manifest schema this app understands. Content that
  /// needs a newer app is skipped until the app is updated.
  static const supportedContentSchema = 1;
}
