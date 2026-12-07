import 'dart:io';

import 'bump_version.dart' as bumper;

const _bold = '\x1B[1m';
const _dim = '\x1B[2m';
const _green = '\x1B[32m';
const _red = '\x1B[31m';
const _yellow = '\x1B[33m';
const _cyan = '\x1B[36m';
const _reset = '\x1B[0m';

const _basePreFlightChecks = [
  (
    label: 'Checking code formatting',
    args: ['format', '--output=none', '--set-exit-if-changed', '.'],
    failureMessage:
        'Code format check failed. Run "dart format ." to fix formatting.',
  ),
  (
    label: 'Running static analysis',
    args: ['analyze', '--fatal-infos', '--fatal-warnings'],
    failureMessage:
        'Static analysis reported issues. Fix errors before releasing.',
  ),
  (
    label: 'Running unit tests',
    args: ['test'],
    failureMessage:
        'Unit tests failed. Ensure all tests pass before releasing.',
  ),
];

const _publishDryRunCheck = (
  label: 'Validating package (pub publish --dry-run)',
  args: ['pub', 'publish', '--dry-run'],
  failureMessage:
      'pub publish dry-run failed. Check pubspec metadata or dependencies.',
);

Never _fail(String message, {String? hint}) {
  stderr.writeln('\n  $_red$_bold❌ Error:$_reset $_red$message$_reset');
  if (hint != null && hint.isNotEmpty) {
    stderr.writeln('     $_dim$hint$_reset');
  }
  stderr.writeln('');
  exit(1);
}

String _formatElapsed(Duration elapsed) {
  final min = elapsed.inMinutes;
  final sec = elapsed.inSeconds % 60;
  return min > 0 ? '${min}m ${sec}s' : '${sec}s';
}

String _readLine(String prompt) {
  stdout.write(prompt);
  final raw = stdin.readLineSync();
  if (raw == null) {
    stdout.writeln('\n${_yellow}Aborted.$_reset');
    exit(0);
  }
  return raw.trim();
}

int _ask(String prompt, List<String> options, {int defaultChoice = 0}) {
  stdout.writeln('\n$_bold$prompt$_reset');
  for (var i = 0; i < options.length; i++) {
    stdout.writeln('  $_cyan[${i + 1}]$_reset ${options[i]}');
  }

  while (true) {
    final input = _readLine(
      '  $_bold❯ Choice [1-${options.length}]$_reset '
      '$_dim[Default: ${defaultChoice + 1}]:$_reset ',
    );
    if (input.isEmpty) return defaultChoice;

    final choice = int.tryParse(input);
    if (choice != null && choice >= 1 && choice <= options.length) {
      return choice - 1;
    }

    stdout.writeln(
      '  ${_red}Please enter a number between 1 and ${options.length}.$_reset',
    );
  }
}

bool _confirm(String prompt, {bool defaultValue = false}) {
  final hint = defaultValue ? '[Y/n]' : '[y/N]';
  final input = _readLine('\n$_bold$prompt$_reset $_dim$hint$_reset ')
      .toLowerCase();
  if (input.isEmpty) return defaultValue;
  return input == 'y' || input == 'yes';
}

bumper.PackageVersion _readCustomVersion(bumper.PackageVersion currentVersion) {
  while (true) {
    stdout.writeln(
      '\n${_bold}Enter new version:$_reset $_dim(e.g. 1.2.0)$_reset',
    );
    final input = _readLine('  $_bold❯ Version:$_reset ');

    try {
      final parsed = bumper.PackageVersion.parse(input);
      if (parsed > currentVersion) return parsed;
      stdout.writeln(
        '  ${_red}Version $parsed must be strictly greater than current '
        '$currentVersion$_reset',
      );
    } on FormatException {
      stdout.writeln(
        '  ${_red}Invalid format. Expected semver: major.minor.patch '
        '(e.g. 1.2.0)$_reset',
      );
    }
  }
}

bumper.PackageVersion? _selectTargetVersion(
  bumper.PackageVersion currentVersion,
) {
  final nextPatch = currentVersion.bump(.patch);
  final nextMinor = currentVersion.bump(.minor);
  final nextMajor = currentVersion.bump(.major);

  final choice = _ask('Select version bump type:', [
    'patch  $_dim→ $nextPatch (bug fixes & minor tweaks)$_reset',
    'minor  $_dim→ $nextMinor (new features, backward compatible)$_reset',
    'major  $_dim→ $nextMajor (breaking API changes)$_reset',
    'custom $_dim→ Enter explicit semver$_reset',
    'none   $_dim→ Keep $currentVersion (pre-flight checks only)$_reset',
  ]);

  return switch (choice) {
    0 => nextPatch,
    1 => nextMinor,
    2 => nextMajor,
    3 => _readCustomVersion(currentVersion),
    _ => null,
  };
}

Future<String> _git(List<String> args, String root) async {
  final result = await Process.run('git', args, workingDirectory: root);
  if (result.exitCode != 0) {
    _fail(
      'git ${args.join(' ')} failed',
      hint: (result.stderr as String).trim(),
    );
  }
  return (result.stdout as String).trim();
}

Future<String?> _tryGit(List<String> args, String root) async {
  final result = await Process.run('git', args, workingDirectory: root);
  if (result.exitCode != 0) return null;
  return (result.stdout as String).trim();
}

Future<void> _runCheck(
  int step,
  int totalSteps,
  String label,
  List<String> args,
  String failureMessage,
  String root,
) async {
  stdout.writeln('\n$_cyan[$step/$totalSteps]$_reset $_bold$label$_reset');
  final sw = Stopwatch()..start();
  final result = await Process.run('dart', args, workingDirectory: root);
  sw.stop();

  if (result.exitCode != 0) {
    final output = '${result.stdout}${result.stderr}'.trim();
    if (output.isNotEmpty) {
      final lines = output.split('\n');
      final tail = lines.length > 20 ? lines.sublist(lines.length - 20) : lines;
      stdout.writeln(tail.join('\n'));
    }
    _fail(failureMessage);
  }

  stdout.writeln(
    '  $_green✓ Passed$_reset $_dim(${_formatElapsed(sw.elapsed)})$_reset',
  );
}

Future<void> _checkGitState(
  String root,
  String branch, {
  required bool hasOrigin,
}) async {
  final status = await _git(['status', '--porcelain'], root);
  if (status.isNotEmpty) {
    _fail(
      'Working tree is not clean. Commit or stash your changes before '
      'releasing.',
      hint: 'Run "git status" to inspect your local changes.',
    );
  }

  if (branch != 'main' && branch != 'master') {
    final proceed = _confirm(
      'Current branch is "$branch" (expected "main" or "master"). '
      'Continue anyway?',
    );
    if (!proceed) {
      _fail('Release aborted. Switch to main/master branch before releasing.');
    }
  }

  if (hasOrigin && branch.isNotEmpty) {
    if (await _tryGit(['fetch', 'origin', branch], root) != null) {
      final remoteHead = await _git(['rev-parse', 'FETCH_HEAD'], root);
      final localHead = await _git(['rev-parse', 'HEAD'], root);
      if (remoteHead != localHead) {
        _fail(
          'Local branch "$branch" is out of sync with origin/$branch.',
          hint: 'Run "git pull" to synchronize before releasing.',
        );
      }
    }
  }
}

Future<void> _checkTagAvailable(
  String root,
  String tag, {
  required bool hasOrigin,
}) async {
  final local = await _git(['tag', '--list', tag], root);
  if (local.isNotEmpty) {
    _fail(
      'Local tag already exists: $tag',
      hint: 'Please bump to a higher version.',
    );
  }

  if (hasOrigin) {
    final remoteTag = await _tryGit([
      'ls-remote',
      '--tags',
      'origin',
      'refs/tags/$tag',
    ], root);
    if (remoteTag != null && remoteTag.isNotEmpty) {
      _fail(
        'Remote tag already exists on origin: $tag',
        hint: 'Please bump to a higher version.',
      );
    }
  }
}

Future<String?> _claudeBullets(String commits) async {
  final prompt = '''
Summarize these git commit messages as user-friendly, concise release notes
bullet points in English for a Dart package. Output only lines beginning with
"- ". Do not output titles or Markdown headers.

$commits''';
  try {
    final result = await Process.run('claude', [
      '-p',
      prompt,
      '--output-format',
      'text',
    ], workingDirectory: Directory.systemTemp.path);
    if (result.exitCode != 0) return null;

    final output = (result.stdout as String).trim();
    if (output.isEmpty ||
        output.split('\n').any((line) => !line.startsWith('- '))) {
      return null;
    }
    return output;
  } on ProcessException {
    return null;
  }
}

Future<void> _generateChangelog(String version, String root) async {
  stdout.writeln('  Generating CHANGELOG.md...');

  final lastTag =
      await _tryGit(['describe', '--tags', '--abbrev=0', 'HEAD'], root) ?? '';

  final commits = await _git([
    'log',
    if (lastTag.isNotEmpty) '$lastTag..HEAD',
    '--pretty=format:%s',
  ], root);

  final subjects = commits
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && !line.startsWith('Merge '))
      .toList();

  final fallbackBullets = subjects.isEmpty
      ? '- Maintenance and stability improvements.'
      : subjects.map((s) => '- $s').join('\n');

  final bullets = subjects.isEmpty
      ? fallbackBullets
      : (await _claudeBullets(subjects.join('\n')) ?? fallbackBullets);

  final date = DateTime.now().toIso8601String().substring(0, 10);

  final changelogFile = File('$root/CHANGELOG.md');
  final existing = changelogFile.existsSync()
      ? await changelogFile.readAsString()
      : '';
  final entryPattern = RegExp(
    '^##\\s+\\[?v?${RegExp.escape(version)}\\]?(?:\\s|\$)',
    multiLine: true,
  );

  if (!entryPattern.hasMatch(existing)) {
    await changelogFile.writeAsString(
      '## $version - $date\n\n$bullets\n\n$existing',
    );
    stdout.writeln('  $_green✓ CHANGELOG.md updated$_reset');
  } else {
    stdout.writeln('  ${_dim}Existing CHANGELOG.md entry preserved.$_reset');
  }
}

Future<void> _publishRelease({
  required String root,
  required bumper.PackageVersion targetVersion,
  required String releaseTag,
  required bool hasOrigin,
  required String branch,
}) async {
  var step = _basePreFlightChecks.length + 1;
  final totalSteps = _basePreFlightChecks.length + 4;

  stdout.writeln(
    '\n$_cyan[${step++}/$totalSteps]$_reset '
    '${_bold}Updating pubspec.yaml$_reset',
  );
  bumper.updatePubspecVersion(
    packagePath: root,
    argument: targetVersion.toString(),
  );
  stdout.writeln('  $_green✓ Version updated to $targetVersion$_reset');

  stdout.writeln(
    '\n$_cyan[${step++}/$totalSteps]$_reset '
    '${_bold}Generating CHANGELOG.md$_reset',
  );
  await _generateChangelog(targetVersion.toString(), root);

  await _runCheck(
    step++,
    totalSteps,
    _publishDryRunCheck.label,
    _publishDryRunCheck.args,
    _publishDryRunCheck.failureMessage,
    root,
  );

  stdout.writeln(
    '\n$_cyan[$step/$totalSteps]$_reset '
    '${_bold}Committing & Tagging Release$_reset',
  );
  await _git(['add', 'pubspec.yaml', 'CHANGELOG.md'], root);
  await _git(['commit', '-m', 'release: $releaseTag'], root);
  await _git(['tag', '-a', releaseTag, '-m', 'Release $releaseTag'], root);

  if (hasOrigin && branch.isNotEmpty) {
    stdout.writeln('  Pushing $branch and $releaseTag to origin...');
    await _git(['push', 'origin', branch], root);
    await _git(['push', 'origin', releaseTag], root);
    stdout.writeln(
      '  $_green✓ Pushed $branch and $releaseTag to origin$_reset',
    );
  } else {
    stdout.writeln(
      '  $_yellow⚠️  No remote "origin" found. Tag $releaseTag created '
      'locally.$_reset',
    );
  }

  if (_confirm('Publish $targetVersion to pub.dev now?')) {
    stdout.writeln('\n${_bold}Publishing to pub.dev...$_reset');
    final process = await Process.start(
      'dart',
      ['pub', 'publish'],
      workingDirectory: root,
      mode: .inheritStdio,
    );
    if (await process.exitCode == 0) {
      stdout.writeln(
        '\n  $_green✓ Published $targetVersion to pub.dev!$_reset',
      );
    } else {
      stdout.writeln('\n  $_red❌ Publishing failed or was cancelled.$_reset');
    }
  }

  stdout.writeln('\n$_green${_bold}Release complete: $releaseTag$_reset\n');
}

void _printHelp() {
  stdout.writeln('''

${_bold}Dart Profanity — Release CLI$_reset

${_bold}USAGE:$_reset
  ./scripts/release/release.sh [options]
  dart run scripts/release/release.dart [options]

${_bold}OPTIONS:$_reset
  $_cyan-h, --help$_reset        Show this help message
  $_cyan--dry-run$_reset         Run pre-flight checks without releasing
''');
}

Future<void> main(List<String> arguments) async {
  if (arguments.contains('--help') || arguments.contains('-h')) {
    _printHelp();
    return;
  }

  final sigintSub = ProcessSignal.sigint.watch().listen((_) {
    stdout.writeln('\n\n  $_yellow⚠️  Release cancelled by user.$_reset\n');
    exit(130);
  });

  try {
    final isDryRun = arguments.contains('--dry-run');
    final root =
        await _tryGit([
          'rev-parse',
          '--show-toplevel',
        ], Directory.current.path) ??
        _fail('No Git repository found. Please run within a git repository.');

    final curVersion = bumper.readPubspecVersion(root);
    stdout.writeln(
      '\n$_cyan${_bold}Dart Profanity — Release CLI$_reset '
      '$_dim(current: $curVersion)$_reset',
    );

    final selectedVersion = _selectTargetVersion(curVersion);
    final targetVersion = selectedVersion ?? curVersion;
    final shouldPublish = selectedVersion != null && !isDryRun;
    final releaseTag = 'v$targetVersion';

    final tagSummary = shouldPublish
        ? '$_green$releaseTag$_reset'
        : '${_dim}none$_reset';
    final pushSummary = shouldPublish
        ? '${_cyan}commit & push to origin$_reset'
        : '${_dim}skipped$_reset';
    stdout.writeln('''

${_bold}Release Summary$_reset
  Current Version : $_dim$curVersion$_reset
  Target Version  : $_green$targetVersion$_reset
  Tag             : $tagSummary
  Git Push        : $pushSummary''');

    if (!_confirm('Start release workflow?', defaultValue: true)) {
      stdout.writeln('\n  ${_yellow}Release cancelled.$_reset\n');
      return;
    }

    var hasOrigin = false;
    var branch = '';
    if (shouldPublish) {
      final remotes = await _git(['remote'], root);
      hasOrigin = remotes.split('\n').map((r) => r.trim()).contains('origin');
      branch = await _git(['branch', '--show-current'], root);
      await _checkGitState(root, branch, hasOrigin: hasOrigin);
      await _checkTagAvailable(root, releaseTag, hasOrigin: hasOrigin);
    }

    final totalSteps = _basePreFlightChecks.length + (shouldPublish ? 4 : 1);
    var step = 1;
    for (final (:label, :args, :failureMessage) in _basePreFlightChecks) {
      await _runCheck(step++, totalSteps, label, args, failureMessage, root);
    }

    if (!shouldPublish) {
      await _runCheck(
        step,
        totalSteps,
        _publishDryRunCheck.label,
        _publishDryRunCheck.args,
        _publishDryRunCheck.failureMessage,
        root,
      );
      stdout.writeln(
        '\n  $_green✅ All pre-flight checks passed successfully!$_reset\n',
      );
      return;
    }

    await _publishRelease(
      root: root,
      targetVersion: targetVersion,
      releaseTag: releaseTag,
      hasOrigin: hasOrigin,
      branch: branch,
    );
  } finally {
    await sigintSub.cancel();
  }
}
