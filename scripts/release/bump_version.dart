import 'dart:io';

/// Semantic version component to increment.
enum BumpType { major, minor, patch }

/// Semantic version (`major.minor.patch` with optional `+build` number).
final class const PackageVersion({
  required final int major,
  required final int minor,
  required final int patch,
  final int? build,
}) implements Comparable<PackageVersion> {
  static final _pattern = RegExp(r'^(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?$');

  /// Parses a semantic version string such as `1.2.3` or `1.2.3+4`.
  factory PackageVersion.parse(String raw) {
    final match = _pattern.firstMatch(raw.trim());
    if (match == null) {
      throw FormatException('Invalid semantic version format: "$raw"');
    }

    final buildGroup = match.group(4);
    return PackageVersion(
      major: int.parse(match.group(1)!),
      minor: int.parse(match.group(2)!),
      patch: int.parse(match.group(3)!),
      build: buildGroup == null ? null : int.parse(buildGroup),
    );
  }

  /// Returns the next version after incrementing [type], clearing [build].
  PackageVersion bump(BumpType type) => switch (type) {
    .major => PackageVersion(major: major + 1, minor: 0, patch: 0),
    .minor => PackageVersion(major: major, minor: minor + 1, patch: 0),
    .patch => PackageVersion(major: major, minor: minor, patch: patch + 1),
  };

  @override
  int compareTo(PackageVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    if (patch != other.patch) return patch.compareTo(other.patch);
    return switch ((build, other.build)) {
      (final a?, final b?) => a.compareTo(b),
      _ => 0,
    };
  }

  /// Whether this version is strictly greater than [other].
  bool operator >(PackageVersion other) => compareTo(other) > 0;

  /// Whether this version is strictly smaller than [other].
  bool operator <(PackageVersion other) => compareTo(other) < 0;

  /// Whether this version is greater than or equal to [other].
  bool operator >=(PackageVersion other) => compareTo(other) >= 0;

  /// Whether this version is smaller than or equal to [other].
  bool operator <=(PackageVersion other) => compareTo(other) <= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PackageVersion &&
          major == other.major &&
          minor == other.minor &&
          patch == other.patch &&
          build == other.build;

  @override
  int get hashCode => Object.hash(major, minor, patch, build);

  @override
  String toString() =>
      build == null ? '$major.$minor.$patch' : '$major.$minor.$patch+$build';
}

/// Resolves the next version from [argument] (`major`, `minor`, `patch`, or explicit semver).
PackageVersion resolveNextVersion(PackageVersion current, String argument) {
  final trimmed = argument.trim();
  return switch (trimmed) {
    'major' => current.bump(.major),
    'minor' => current.bump(.minor),
    'patch' => current.bump(.patch),
    _ => _parseExplicitVersion(current, trimmed),
  };
}

PackageVersion _parseExplicitVersion(PackageVersion current, String raw) {
  final next = PackageVersion.parse(raw);
  if (next <= current) {
    throw ArgumentError(
      'New version $next must be greater than current version $current.',
    );
  }
  return next;
}

final _versionLinePattern = RegExp(
  r'^(version:[ \t]*)([^\s#]+)',
  multiLine: true,
);

({String content, PackageVersion version}) _readPubspec(File file) {
  final content = file.readAsStringSync();
  final match = _versionLinePattern.firstMatch(content);
  if (match == null) {
    throw const FormatException(
      'Missing or invalid "version:" entry in pubspec.yaml',
    );
  }
  return (content: content, version: PackageVersion.parse(match.group(2)!));
}

/// Reads the current package version from `pubspec.yaml` in [packagePath].
PackageVersion readPubspecVersion(String packagePath) =>
    _readPubspec(File('$packagePath/pubspec.yaml')).version;

/// Updates `version:` in `pubspec.yaml` under [packagePath] and returns the new version.
PackageVersion updatePubspecVersion({
  required String packagePath,
  required String argument,
  void Function(String message)? log,
}) {
  final file = File('$packagePath/pubspec.yaml');
  final (:content, version: current) = _readPubspec(file);
  final next = resolveNextVersion(current, argument);
  final updated = content.replaceFirstMapped(
    _versionLinePattern,
    (m) => '${m[1]}$next',
  );
  file.writeAsStringSync(updated);

  log?.call('Updated pubspec.yaml version: $current -> $next');
  return next;
}

void main(List<String> arguments) {
  if (arguments.isEmpty) {
    stdout.writeln(
      'Usage: dart run scripts/release/bump_version.dart <major|minor|patch|<version>>',
    );
    exitCode = 64;
    return;
  }

  try {
    final next = updatePubspecVersion(
      packagePath: Directory.current.path,
      argument: arguments[0],
      log: stdout.writeln,
    );
    stdout.writeln('Successfully bumped version to $next');
  } on FormatException catch (e) {
    stderr.writeln('Error: ${e.message}');
    exitCode = 64;
  } on ArgumentError catch (e) {
    stderr.writeln('Error: ${e.message}');
    exitCode = 65;
  } on FileSystemException catch (e) {
    stderr.writeln('Failed to bump version: ${e.message}');
    exitCode = 1;
  }
}
