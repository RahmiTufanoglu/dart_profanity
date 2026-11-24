import 'dart:io';

import 'package:test/test.dart';

import '../scripts/release/bump_version.dart';

void main() {
  group('PackageVersion', () {
    test('creates instance directly with const constructor', () {
      const v = PackageVersion(major: 1, minor: 2, patch: 3, build: 4);
      expect(v.major, equals(1));
      expect(v.minor, equals(2));
      expect(v.patch, equals(3));
      expect(v.build, equals(4));
    });

    test('parses standard semver correctly', () {
      final v = PackageVersion.parse('1.2.3');
      expect(v.major, equals(1));
      expect(v.minor, equals(2));
      expect(v.patch, equals(3));
      expect(v.build, isNull);
      expect(v.toString(), equals('1.2.3'));
    });

    test('parses semver with build number', () {
      final v = PackageVersion.parse('2.0.1+42');
      expect(v.major, equals(2));
      expect(v.minor, equals(0));
      expect(v.patch, equals(1));
      expect(v.build, equals(42));
      expect(v.toString(), equals('2.0.1+42'));
    });

    test('parses semver with surrounding whitespace', () {
      final v = PackageVersion.parse('  3.4.5  ');
      expect(v.major, equals(3));
      expect(v.minor, equals(4));
      expect(v.patch, equals(5));
    });

    test('throws FormatException on invalid version strings', () {
      expect(() => PackageVersion.parse(''), throwsFormatException);
      expect(() => PackageVersion.parse('   '), throwsFormatException);
      expect(() => PackageVersion.parse('invalid'), throwsFormatException);
      expect(() => PackageVersion.parse('1.0'), throwsFormatException);
      expect(() => PackageVersion.parse('1.0.0.0'), throwsFormatException);
      expect(() => PackageVersion.parse('1.a.0'), throwsFormatException);
      expect(() => PackageVersion.parse('v1.0.0'), throwsFormatException);
      expect(() => PackageVersion.parse('-1.0.0'), throwsFormatException);
    });

    test('bumps patch correctly and clears build number', () {
      final v = PackageVersion.parse('1.1.0+99');
      final bumped = v.bump(BumpType.patch);
      expect(bumped.toString(), equals('1.1.1'));
      expect(bumped.build, isNull);
    });

    test('bumps minor correctly and clears build number', () {
      final v = PackageVersion.parse('1.1.5+10');
      final bumped = v.bump(BumpType.minor);
      expect(bumped.toString(), equals('1.2.0'));
      expect(bumped.build, isNull);
    });

    test('bumps major correctly and clears build number', () {
      final v = PackageVersion.parse('1.5.9+7');
      final bumped = v.bump(BumpType.major);
      expect(bumped.toString(), equals('2.0.0'));
      expect(bumped.build, isNull);
    });

    test('compares versions accurately with all relational operators', () {
      final v1 = PackageVersion.parse('1.0.0');
      final v2 = PackageVersion.parse('1.0.1');
      final v3 = PackageVersion.parse('1.1.0');
      final v4 = PackageVersion.parse('2.0.0');

      expect(v1 < v2, isTrue);
      expect(v1 <= v2, isTrue);
      expect(v2 <= v2, isTrue);
      expect(v2 < v3, isTrue);
      expect(v3 < v4, isTrue);
      expect(v4 > v1, isTrue);
      expect(v4 >= v1, isTrue);
      expect(v4 >= v4, isTrue);
      expect(v1 == PackageVersion.parse('1.0.0'), isTrue);
    });

    test('compares versions with build metadata', () {
      final vBuild1 = PackageVersion.parse('1.0.0+1');
      final vBuild2 = PackageVersion.parse('1.0.0+2');
      final vNoBuild = PackageVersion.parse('1.0.0');

      expect(vBuild1 < vBuild2, isTrue);
      expect(vBuild2 > vBuild1, isTrue);
      expect(vBuild1.compareTo(vNoBuild), equals(0));
    });

    test('satisfies equality and hashCode contract', () {
      const a = PackageVersion(major: 1, minor: 2, patch: 3, build: 4);
      const b = PackageVersion(major: 1, minor: 2, patch: 3, build: 4);
      const diffMajor = PackageVersion(major: 2, minor: 2, patch: 3, build: 4);
      const diffMinor = PackageVersion(major: 1, minor: 3, patch: 3, build: 4);
      const diffPatch = PackageVersion(major: 1, minor: 2, patch: 4, build: 4);
      const diffBuild = PackageVersion(major: 1, minor: 2, patch: 3, build: 5);

      expect(a == b, isTrue);
      expect(a.hashCode == b.hashCode, isTrue);
      expect(a == a, isTrue);
      expect(a == diffMajor, isFalse);
      expect(a == diffMinor, isFalse);
      expect(a == diffPatch, isFalse);
      expect(a == diffBuild, isFalse);
      expect((a as Object) == '1.2.3+4', isFalse);
    });

    test('formats toString with and without build metadata', () {
      expect(
        const PackageVersion(major: 1, minor: 2, patch: 3).toString(),
        equals('1.2.3'),
      );
      expect(
        const PackageVersion(
          major: 1,
          minor: 2,
          patch: 3,
          build: 12,
        ).toString(),
        equals('1.2.3+12'),
      );
    });
  });

  group('parseArgument', () {
    test('parses named bump types', () {
      expect(parseArgument('major'), isA<PartBumpTarget>());
      expect(parseArgument('minor'), isA<PartBumpTarget>());
      expect(parseArgument('patch'), isA<PartBumpTarget>());
    });

    test('trims surrounding whitespace from argument', () {
      final majorTarget = parseArgument('  major  ') as PartBumpTarget;
      expect(majorTarget.type, equals(BumpType.major));

      final explicitTarget = parseArgument(' 1.2.3 ') as ExplicitBumpTarget;
      expect(explicitTarget.version.toString(), equals('1.2.3'));
    });

    test('parses explicit semver argument with and without build number', () {
      final target1 = parseArgument('2.3.4');
      expect(target1, isA<ExplicitBumpTarget>());
      expect(
        (target1 as ExplicitBumpTarget).version.toString(),
        equals('2.3.4'),
      );

      final target2 = parseArgument('3.0.0+42');
      expect(target2, isA<ExplicitBumpTarget>());
      expect((target2 as ExplicitBumpTarget).version.build, equals(42));
    });

    test('throws InvalidArgumentException on invalid input', () {
      expect(
        () => parseArgument('foo_bar'),
        throwsA(isA<InvalidArgumentException>()),
      );
      expect(
        () => parseArgument('1.0'),
        throwsA(isA<InvalidArgumentException>()),
      );
    });
  });

  group('Exceptions', () {
    test('InvalidArgumentException.toString formats meaningful message', () {
      const ex = InvalidArgumentException('bad_input');
      expect(ex.argument, equals('bad_input'));
      expect(ex.toString(), contains('bad_input'));
      expect(ex.toString(), contains('Expected: major, minor, patch'));
    });

    test(
      'VersionRegressionException.toString formats current and next versions',
      () {
        final ex = VersionRegressionException(
          current: PackageVersion.parse('2.0.0'),
          next: PackageVersion.parse('1.0.0'),
        );
        expect(ex.toString(), contains('2.0.0'));
        expect(ex.toString(), contains('1.0.0'));
        expect(ex.toString(), contains('must be greater than'));
      },
    );
  });

  group('readPubspec', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('profanity_read_test_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('throws FileSystemException when pubspec.yaml is not found', () {
      expect(
        () => readPubspec('${tempDir.path}/nonexistent_subfolder'),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('throws FormatException when version field is missing', () {
      final pubspec = File('${tempDir.path}/pubspec.yaml');
      pubspec.writeAsStringSync('''
name: invalid_pkg
description: Package without version
environment:
  sdk: ^3.0.0
''');
      expect(() => readPubspec(tempDir.path), throwsFormatException);
    });

    test('correctly parses file without trailing newline', () {
      final pubspec = File('${tempDir.path}/pubspec.yaml');
      pubspec.writeAsStringSync('name: no_newline\nversion: 1.0.0');

      final result = readPubspec(tempDir.path);
      expect(result.version.toString(), equals('1.0.0'));
      expect(result.trailingNewline, isFalse);
    });
  });

  group('updatePubspecVersion', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('profanity_test_');
      final pubspec = File('${tempDir.path}/pubspec.yaml');
      pubspec.writeAsStringSync('''
name: sample_package
description: A sample test package
version: 1.0.0 # Initial version comment
environment:
  sdk: ^3.0.0
''');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('bumps version and preserves comments', () {
      final next = updatePubspecVersion(
        packagePath: tempDir.path,
        argument: 'minor',
      );
      expect(next.toString(), equals('1.1.0'));

      final content = File('${tempDir.path}/pubspec.yaml').readAsStringSync();
      expect(content, contains('version: 1.1.0 # Initial version comment'));
    });

    test('bumps version to explicit semver argument', () {
      final next = updatePubspecVersion(
        packagePath: tempDir.path,
        argument: '2.5.0',
      );
      expect(next.toString(), equals('2.5.0'));

      final content = File('${tempDir.path}/pubspec.yaml').readAsStringSync();
      expect(content, contains('version: 2.5.0 # Initial version comment'));
    });

    test('invokes logger callback when provided', () {
      final logMessages = <String>[];
      updatePubspecVersion(
        packagePath: tempDir.path,
        argument: 'patch',
        log: logMessages.add,
      );

      expect(logMessages, hasLength(1));
      expect(
        logMessages.first,
        equals('Updated pubspec.yaml version: 1.0.0 -> 1.0.1'),
      );
    });

    test('preserves file without trailing newline during update', () {
      final pubspec = File('${tempDir.path}/pubspec.yaml');
      pubspec.writeAsStringSync('name: test_pkg\nversion: 1.0.0');

      updatePubspecVersion(packagePath: tempDir.path, argument: 'patch');

      final content = pubspec.readAsStringSync();
      expect(content.endsWith('\n'), isFalse);
      expect(content, equals('name: test_pkg\nversion: 1.0.1'));
    });

    test('throws VersionRegressionException on downgrade', () {
      expect(
        () =>
            updatePubspecVersion(packagePath: tempDir.path, argument: '0.9.0'),
        throwsA(isA<VersionRegressionException>()),
      );
    });
  });
}
