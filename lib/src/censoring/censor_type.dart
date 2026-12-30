/// Defines how profanity words should be masked.
enum CensorType {
  /// Censoring replaces the entire profanity word.
  full,

  /// Censoring keeps the first letter and masks the remainder of the word.
  firstLetter,
}
