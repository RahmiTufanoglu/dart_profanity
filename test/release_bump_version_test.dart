import 'dart:io';

import 'package:test/test.dart';

import '../scripts/release/bump_version.dart';

Directory _createTempDir() {
  final dir = Directory.systemTemp.createTempSync('profanity_test_');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return dir;
}

Directory _createTempPackage(String pubspecContent) {
  final dir = _createTempDir();
  File('${dir.path}/pubspec.yaml').writeAsStringSync(pubspecContent);
  return dir;
}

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
      expect(() => PackageVersion.parse('1.2.3+abc'), throwsFormatException);
    });

    test('bumps patch, minor, and major correctly and clears build number', () {
      expect(
        PackageVersion.parse('1.1.0+99').bump(.patch).toString(),
        equals('1.1.1'),
      );
      expect(
        PackageVersion.parse('1.1.5+10').bump(.minor).toString(),
        equals('1.2.0'),
      );
      expect(
        PackageVersion.parse('1.5.9+7').bump(.major).toString(),
        equals('2.0.0'),
      );
      expect(PackageVersion.parse('1.5.9+7').bump(.major).build, isNull);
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

      expect(vNoBuild < vBuild1, isTrue);
      expect(vBuild1 > vNoBuild, isTrue);
      expect(vBuild1 < vBuild2, isTrue);
      expect(vBuild2 > vBuild1, isTrue);
      expect(vNoBuild < vBuild2, isTrue);
      expect(vNoBuild.compareTo(PackageVersion.parse('1.0.0')), equals(0));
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

  group('resolveNextVersion', () {
    const current = PackageVersion(major: 1, minor: 2, patch: 3);

    test('resolves named bump types and trims surrounding whitespace', () {
      expect(resolveNextVersion(current, 'major').toString(), equals('2.0.0'));
      expect(resolveNextVersion(current, 'minor').toString(), equals('1.3.0'));
      expect(resolveNextVersion(current, 'patch').toString(), equals('1.2.4'));
      expect(
        resolveNextVersion(current, '  major  ').toString(),
        equals('2.0.0'),
      );
    });

    test('resolves explicit semver with and without build number', () {
      expect(
        resolveNextVersion(current, ' 2.3.4 ').toString(),
        equals('2.3.4'),
      );
      final withBuild = resolveNextVersion(current, '3.0.0+42');
      expect(withBuild.toString(), equals('3.0.0+42'));
      expect(withBuild.build, equals(42));
    });

    test('throws FormatException on invalid argument', () {
      expect(
        () => resolveNextVersion(current, 'foo_bar'),
        throwsFormatException,
      );
      expect(() => resolveNextVersion(current, '1.0'), throwsFormatException);
      expect(
        () => resolveNextVersion(current, '1.2.3+abc'),
        throwsFormatException,
      );
    });

    test('throws ArgumentError on version regression or equality', () {
      expect(() => resolveNextVersion(current, '1.2.3'), throwsArgumentError);
      expect(() => resolveNextVersion(current, '1.0.0'), throwsArgumentError);
      expect(
        () => resolveNextVersion(PackageVersion.parse('1.0.0+1'), '1.0.0'),
        throwsArgumentError,
      );
    });

    test('accepts higher build number for same semver core', () {
      final next = resolveNextVersion(PackageVersion.parse('1.0.0'), '1.0.0+1');
      expect(next.toString(), equals('1.0.0+1'));
    });
  });

  group('readPubspecVersion', () {
    test('throws FileSystemException when pubspec.yaml is not found', () {
      final dir = _createTempDir();
      expect(
        () => readPubspecVersion('${dir.path}/nonexistent_subfolder'),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('throws FormatException when version field is missing', () {
      final dir = _createTempPackage('''
name: invalid_pkg
description: Package without version
environment:
  sdk: ^3.0.0
''');
      expect(() => readPubspecVersion(dir.path), throwsFormatException);
    });

    test('correctly parses file without trailing newline', () {
      final dir = _createTempPackage('name: no_newline\nversion: 1.0.0');
      expect(readPubspecVersion(dir.path).toString(), equals('1.0.0'));
    });
  });

  group('updatePubspecVersion', () {
    const samplePubspec = '''
name: sample_package
description: A sample test package
version: 1.0.0 # Initial version comment
environment:
  sdk: ^3.0.0
''';

    test('bumps version and preserves comments', () {
      final dir = _createTempPackage(samplePubspec);
      final next = updatePubspecVersion(
        packagePath: dir.path,
        argument: 'minor',
      );
      expect(next.toString(), equals('1.1.0'));

      final content = File('${dir.path}/pubspec.yaml').readAsStringSync();
      expect(content, contains('version: 1.1.0 # Initial version comment'));
    });

    test('bumps version to explicit semver argument', () {
      final dir = _createTempPackage(samplePubspec);
      final next = updatePubspecVersion(
        packagePath: dir.path,
        argument: '2.5.0',
      );
      expect(next.toString(), equals('2.5.0'));

      final content = File('${dir.path}/pubspec.yaml').readAsStringSync();
      expect(content, contains('version: 2.5.0 # Initial version comment'));
    });

    test('invokes logger callback when provided', () {
      final dir = _createTempPackage(samplePubspec);
      final logMessages = <String>[];
      updatePubspecVersion(
        packagePath: dir.path,
        argument: 'patch',
        log: logMessages.add,
      );

      expect(
        logMessages,
        equals(['Updated pubspec.yaml version: 1.0.0 -> 1.0.1']),
      );
    });

    test('preserves file without trailing newline during update', () {
      final dir = _createTempPackage('name: test_pkg\nversion: 1.0.0');
      updatePubspecVersion(packagePath: dir.path, argument: 'patch');

      final content = File('${dir.path}/pubspec.yaml').readAsStringSync();
      expect(content.endsWith('\n'), isFalse);
      expect(content, equals('name: test_pkg\nversion: 1.0.1'));
    });

    test('throws ArgumentError on downgrade', () {
      final dir = _createTempPackage(samplePubspec);
      expect(
        () => updatePubspecVersion(packagePath: dir.path, argument: '0.9.0'),
        throwsArgumentError,
      );
    });
  });
}
