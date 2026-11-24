import 'dart:io';

/// The part of the semantic version to bump.
enum BumpType {
  /// Increments the major version component (e.g. 1.2.3 -> 2.0.0).
  major,

  /// Increments the minor version component (e.g. 1.2.3 -> 1.3.0).
  minor,

  /// Increments the patch version component (e.g. 1.2.3 -> 1.2.4).
  patch,
}

/// Target representation of a version bump operation.
sealed class BumpTarget {
  const BumpTarget();
}

/// Bump target based on a predefined [BumpType].
final class PartBumpTarget extends BumpTarget {
  /// Creates a [PartBumpTarget] for the specified [type].
  const PartBumpTarget(this.type);

  /// The version component to increment.
  final BumpType type;
}

/// Bump target based on an explicit target version string.
final class ExplicitBumpTarget extends BumpTarget {
  /// Creates an [ExplicitBumpTarget] with the given [version].
  const ExplicitBumpTarget(this.version);

  /// The explicit target version.
  final PackageVersion version;
}

/// Thrown when a CLI argument cannot be parsed as a [BumpType] or semantic version.
class InvalidArgumentException implements Exception {
  /// Creates an [InvalidArgumentException] for [argument].
  const InvalidArgumentException(this.argument);

  /// The invalid argument provided.
  final String argument;

  @override
  String toString() =>
      'Invalid argument: "$argument". Expected: major, minor, patch '
      'or an explicit semver (e.g. 1.2.0).';
}

/// Thrown when the new version is not greater than the current version.
class VersionRegressionException implements Exception {
  /// Creates a [VersionRegressionException].
  const VersionRegressionException({required this.current, required this.next});

  /// The current package version.
  final PackageVersion current;

  /// The proposed next version.
  final PackageVersion next;

  @override
  String toString() =>
      'New version $next must be greater than current version $current.';
}

/// Represents a semantic version for a Dart package.
class PackageVersion implements Comparable<PackageVersion> {
  /// Creates a [PackageVersion] with [major], [minor], [patch], and optional [build].
  const PackageVersion({
    required this.major,
    required this.minor,
    required this.patch,
    this.build,
  });

  /// Parses a semantic version string (e.g. `1.2.3` or `1.2.3+4`).
  factory PackageVersion.parse(String raw) {
    final buildSplit = raw.split('+');
    final semverPart = buildSplit[0].trim();
    final buildPart = buildSplit.length > 1
        ? int.tryParse(buildSplit[1].trim())
        : null;

    final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)$').firstMatch(semverPart);
    if (match == null) {
      throw FormatException('Invalid semantic version format: "$raw"');
    }

    final major = int.parse(match.group(1)!);
    final minor = int.parse(match.group(2)!);
    final patch = int.parse(match.group(3)!);

    return PackageVersion(
      major: major,
      minor: minor,
      patch: patch,
      build: buildPart,
    );
  }

  /// Major version incremented on breaking changes.
  final int major;

  /// Minor version incremented on backward-compatible features.
  final int minor;

  /// Patch version incremented on backward-compatible bug fixes.
  final int patch;

  /// Optional build metadata number (if present).
  final int? build;

  /// Returns the next [PackageVersion] based on the specified [BumpType].
  PackageVersion bump(BumpType type) {
    return switch (type) {
      BumpType.major => PackageVersion(major: major + 1, minor: 0, patch: 0),
      BumpType.minor => PackageVersion(
        major: major,
        minor: minor + 1,
        patch: 0,
      ),
      BumpType.patch => PackageVersion(
        major: major,
        minor: minor,
        patch: patch + 1,
      ),
    };
  }

  @override
  int compareTo(PackageVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    if (patch != other.patch) return patch.compareTo(other.patch);
    if (build != null && other.build != null) {
      return build!.compareTo(other.build!);
    }
    return 0;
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
          runtimeType == other.runtimeType &&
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

/// Parses a command-line argument into a [BumpTarget].
BumpTarget parseArgument(String argument) {
  final trimmed = argument.trim();
  final bumpType = BumpType.values.where((b) => b.name == trimmed).firstOrNull;
  if (bumpType != null) {
    return PartBumpTarget(bumpType);
  }

  if (RegExp(r'^\d+\.\d+\.\d+(?:\+\d+)?$').hasMatch(trimmed)) {
    return ExplicitBumpTarget(PackageVersion.parse(trimmed));
  }

  throw InvalidArgumentException(trimmed);
}

/// Reads `pubspec.yaml` from [packagePath] and returns its version information.
({
  List<String> lines,
  int index,
  PackageVersion version,
  String comment,
  bool trailingNewline,
})
readPubspec(String packagePath) {
  final file = File('$packagePath/pubspec.yaml');
  if (!file.existsSync()) {
    throw FileSystemException(
      'pubspec.yaml not found at $packagePath',
      file.path,
    );
  }

  final content = file.readAsStringSync();
  final lines = file.readAsLinesSync();
  final versionLine = RegExp(r'^version:\s*([^\s#]+)(\s*(?:#.*)?)$');

  final index = lines.indexWhere(versionLine.hasMatch);
  if (index == -1) {
    throw const FormatException(
      'Missing or invalid "version:" entry in pubspec.yaml',
    );
  }

  final match = versionLine.firstMatch(lines[index])!;
  final rawVersion = match.group(1)!;
  final comment = match.group(2) ?? '';

  return (
    lines: lines,
    index: index,
    version: PackageVersion.parse(rawVersion),
    comment: comment,
    trailingNewline: content.endsWith('\n'),
  );
}

/// Applies a version bump to `pubspec.yaml` in [packagePath] and writes the file.
PackageVersion updatePubspecVersion({
  required String packagePath,
  required String argument,
  void Function(String message)? log,
}) {
  final pubspec = readPubspec(packagePath);
  final target = parseArgument(argument);

  final nextVersion = switch (target) {
    PartBumpTarget(:final type) => pubspec.version.bump(type),
    ExplicitBumpTarget(:final version) => () {
      if (version <= pubspec.version) {
        throw VersionRegressionException(
          current: pubspec.version,
          next: version,
        );
      }
      return version;
    }(),
  };

  final updatedLines = [...pubspec.lines]
    ..[pubspec.index] = 'version: $nextVersion${pubspec.comment}';

  final output =
      '${updatedLines.join('\n')}${pubspec.trailingNewline ? '\n' : ''}';
  File('$packagePath/pubspec.yaml').writeAsStringSync(output);

  log?.call('Updated pubspec.yaml version: ${pubspec.version} -> $nextVersion');
  return nextVersion;
}

/// Entry point when executed directly via `dart run scripts/release/bump_version.dart <argument>`.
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
  } on InvalidArgumentException catch (e) {
    stderr.writeln('Error: $e');
    exitCode = 64;
  } on VersionRegressionException catch (e) {
    stderr.writeln('Error: $e');
    exitCode = 65;
  } on Exception catch (e) {
    stderr.writeln('Failed to bump version: $e');
    exitCode = 1;
  }
}
