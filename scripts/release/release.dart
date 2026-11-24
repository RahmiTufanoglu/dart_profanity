import 'dart:io';

import 'bump_version.dart' as bumper;

// ── ANSI & Styling ───────────────────────────────────────────────────────────

const _bold = '\x1B[1m';
const _dim = '\x1B[2m';
const _green = '\x1B[32m';
const _red = '\x1B[31m';
const _yellow = '\x1B[33m';
const _cyan = '\x1B[36m';
const _reset = '\x1B[0m';

String _stripAnsi(String text) =>
    text.replaceAll(RegExp(r'\x1B\[[0-9;]*[a-zA-Z]'), '');

int _visualWidth(String str) {
  final clean = _stripAnsi(str);
  var width = 0;
  for (final rune in clean.runes) {
    if (rune >= 0xFE00 && rune <= 0xFE0F) continue;
    if ((rune >= 0x1F300 && rune <= 0x1FAFF) ||
        (rune >= 0x2600 && rune <= 0x27BF) ||
        (rune >= 0x2300 && rune <= 0x23FF)) {
      width += 2;
    } else {
      width += 1;
    }
  }
  return width;
}

void _printCard(String title, Map<String, String> items, {int width = 60}) {
  final cleanTitle = ' $title ';
  final titleWidth = _visualWidth(cleanTitle);
  final remaining = width - 4 - titleWidth;
  final topBorder = remaining > 0 ? '─' * remaining : '──';

  stdout.writeln('$_cyan╭──$cleanTitle$topBorder╮$_reset');
  stdout.writeln('$_cyan│${' ' * (width - 2)}│$_reset');

  final maxKeyWidth = items.keys
      .map((k) => _visualWidth(k))
      .fold<int>(0, (prev, len) => len > prev ? len : prev);
  final padCol = maxKeyWidth + 2;

  for (final entry in items.entries) {
    final keyVisual = _visualWidth(entry.key);
    final keyPad = padCol - keyVisual;
    final keyPadded = entry.key + (' ' * (keyPad > 0 ? keyPad : 1));
    final val = entry.value;

    final lineVisual = 2 + _visualWidth(keyPadded) + _visualWidth(val);
    final padding = width - 2 - lineVisual;
    final padStr = padding > 0 ? ' ' * padding : '';

    stdout.writeln(
      '$_cyan│$_reset  $_bold$keyPadded$_reset$val$padStr$_cyan│$_reset',
    );
  }

  stdout.writeln('$_cyan│${' ' * (width - 2)}│$_reset');
  stdout.writeln('$_cyan╰${'─' * (width - 2)}╯$_reset');
}

void _printBanner({
  required String title,
  required String subtitle,
  int width = 60,
}) {
  stdout.writeln('$_cyan╭${'─' * (width - 2)}╮$_reset');
  final line1Visual = 2 + _visualWidth(title);
  final line2Visual = 2 + _visualWidth(subtitle);
  final pad1 = width - 2 - line1Visual;
  final pad2 = width - 2 - line2Visual;

  stdout.writeln(
    '$_cyan│$_reset  $_bold$title$_reset${' ' * (pad1 > 0 ? pad1 : 0)}$_cyan│$_reset',
  );
  stdout.writeln(
    '$_cyan│$_reset  $_dim$subtitle$_reset${' ' * (pad2 > 0 ? pad2 : 0)}$_cyan│$_reset',
  );
  stdout.writeln('$_cyan╰${'─' * (width - 2)}╯$_reset');
}

Never _fail(String message, {String? hint}) {
  stdout.writeln('');
  stdout.writeln('  $_red$_bold❌ Error:$_reset $_red$message$_reset');
  if (hint != null) {
    stdout.writeln('     $_dim$hint$_reset');
  }
  stdout.writeln('');
  exit(1);
}

void _setupSigintHandler() {
  ProcessSignal.sigint.watch().listen((_) {
    stdout.writeln('\n\n  $_yellow⚠️  Release cancelled by user.$_reset\n');
    exit(0);
  });
}

// ── Stopwatch Timer ──────────────────────────────────────────────────────────

final _sw = Stopwatch();

void _timerStart() => _sw
  ..reset()
  ..start();

void _timerEnd() {
  _sw.stop();
  final min = _sw.elapsed.inMinutes;
  final sec = _sw.elapsed.inSeconds % 60;
  stdout.writeln(
    min > 0 ? '  ⏱️  $_dim${min}m ${sec}s$_reset' : '  ⏱️  $_dim${sec}s$_reset',
  );
}

// ── Interactive Prompts ───────────────────────────────────────────────────────

/// Prompts user with a numbered single-choice menu.
Future<int> _ask(
  String prompt,
  List<String> options, {
  int defaultChoice = 0,
  String? step,
}) async {
  stdout.writeln('');
  if (step != null) {
    stdout.writeln('$_cyan$_bold[$step]$_reset $_bold$prompt$_reset');
  } else {
    stdout.writeln('$_bold$prompt$_reset');
  }

  final maxDigits = options.length >= 10 ? 2 : 1;
  for (var i = 0; i < options.length; i++) {
    final numStr = '${i + 1}'.padLeft(maxDigits);
    stdout.writeln('  $_cyan[$numStr]$_reset ${options[i]}');
  }

  while (true) {
    final defaultHint = ' [Default: ${defaultChoice + 1}]';
    stdout.write(
      '  $_bold❯ Choice [1-${options.length}]$_dim$defaultHint:$_reset ',
    );
    final raw = stdin.readLineSync();
    if (raw == null) {
      stdout.writeln('\n${_yellow}Aborted.$_reset');
      exit(0);
    }
    final input = _stripAnsi(raw).trim();
    if (input.isEmpty) {
      final chosen = options[defaultChoice];
      final clean = _stripAnsi(chosen).split('(').first.trim();
      stdout.writeln('  $_green✔ Selected:$_reset $clean');
      return defaultChoice;
    }
    final choice = int.tryParse(input);
    if (choice != null && choice >= 1 && choice <= options.length) {
      final chosen = options[choice - 1];
      final clean = _stripAnsi(chosen).split('(').first.trim();
      stdout.writeln('  $_green✔ Selected:$_reset $clean');
      return choice - 1;
    }
    stdout.writeln(
      '  ${_red}Please enter a number between 1 and ${options.length}.$_reset',
    );
  }
}

/// Prompts user for a yes/no confirmation.
Future<bool> _confirm(String prompt, {bool defaultValue = false}) async {
  final hint = defaultValue ? '[Y/n]' : '[y/N]';
  stdout.write('\n$_bold$prompt$_reset $_dim$hint$_reset ');
  final raw = stdin.readLineSync();
  if (raw == null) {
    stdout.writeln('\n${_yellow}Aborted.$_reset');
    exit(0);
  }
  final trimmed = _stripAnsi(raw).trim().toLowerCase();
  if (trimmed.isEmpty) return defaultValue;
  return trimmed == 'y' || trimmed == 'yes';
}

/// Reads a semantic version string from stdin and validates it is strictly greater than [currentVersion].
Future<bumper.PackageVersion> _readCustomVersion(
  String prompt,
  bumper.PackageVersion currentVersion,
) async {
  while (true) {
    stdout.writeln('\n$_bold$prompt$_reset $_dim(e.g. 1.2.0)$_reset');
    stdout.write('  $_bold❯ Version:$_reset ');
    final raw = stdin.readLineSync();
    if (raw == null) {
      stdout.writeln('\n${_yellow}Aborted.$_reset');
      exit(0);
    }
    final input = _stripAnsi(raw).trim();

    bumper.PackageVersion parsed;
    try {
      parsed = bumper.PackageVersion.parse(input);
    } on FormatException {
      stdout.writeln(
        '  ${_red}Invalid format. Expected semver: major.minor.patch (e.g. 1.2.0)$_reset',
      );
      continue;
    }

    if (parsed <= currentVersion) {
      stdout.writeln(
        '  ${_red}Version $parsed must be strictly greater than current $currentVersion$_reset',
      );
      continue;
    }
    stdout.writeln('  $_green✔ Custom version: $parsed$_reset');
    return parsed;
  }
}

// ── Process Helpers ──────────────────────────────────────────────────────────

/// Runs a command silently, streaming to a log file. On failure, outputs the tail of the log.
Future<bool> _runSilent(
  String exe,
  List<String> args, {
  required String cwd,
  required String logFile,
}) async {
  final result = await Process.run(exe, args, workingDirectory: cwd);
  final output = '${result.stdout}${result.stderr}';
  await File(logFile).writeAsString(output);

  if (result.exitCode != 0) {
    final lines = output.trim().split('\n');
    stdout.writeln(
      (lines.length > 20 ? lines.sublist(lines.length - 20) : lines).join('\n'),
    );
    return false;
  }
  return true;
}

/// Runs a command streaming its output directly to standard stdout and stderr.
Future<bool> _runStreaming(
  String exe,
  List<String> args, {
  required String cwd,
}) async {
  final process = await Process.start(exe, args, workingDirectory: cwd);
  process.stdout.listen(stdout.add);
  process.stderr.listen(stderr.add);
  return await process.exitCode == 0;
}

/// Runs a git command and terminates the release on error.
Future<void> _runGit(List<String> args, String root) async {
  final result = await Process.run('git', args, workingDirectory: root);
  if (result.exitCode != 0) {
    _fail(
      'git ${args.join(' ')} failed',
      hint: (result.stderr as String).trim(),
    );
  }
}

/// Runs a git command and returns its trimmed standard output.
Future<String> _gitOutput(List<String> args, String root) async {
  final result = await Process.run('git', args, workingDirectory: root);
  if (result.exitCode != 0) {
    _fail(
      'git ${args.join(' ')} failed',
      hint: (result.stderr as String).trim(),
    );
  }
  return (result.stdout as String).trim();
}

// ── Git Pre-Checks ───────────────────────────────────────────────────────────

/// Checks the state of git working directory and branch sync.
Future<void> _checkGitState(String root, {required bool publishing}) async {
  final paths = publishing
      ? <String>[]
      : <String>['--', 'pubspec.yaml', 'CHANGELOG.md', 'RELEASE_NOTES.md'];
  final status = await _gitOutput(['status', '--porcelain', ...paths], root);

  if (status.isNotEmpty) {
    _fail(
      publishing
          ? 'Working tree is not clean. Commit or stash your changes before releasing.'
          : 'Release files (pubspec.yaml / CHANGELOG.md) have unstaged local changes.',
      hint: 'Run "git status" to inspect your local changes.',
    );
  }

  if (!publishing) return;

  final branch = await _gitOutput(['branch', '--show-current'], root);
  if (branch != 'main' && branch != 'master') {
    final proceed = await _confirm(
      'Current branch is "$branch" (expected "main" or "master"). Continue anyway?',
      defaultValue: false,
    );
    if (!proceed) {
      _fail('Release aborted. Switch to main/master branch before releasing.');
    }
  }

  // Check remote synchronization if origin exists
  final remotes = await _gitOutput(['remote'], root);
  if (remotes.contains('origin')) {
    final fetchResult = await Process.run('git', [
      'fetch',
      'origin',
      branch,
    ], workingDirectory: root);
    if (fetchResult.exitCode == 0) {
      final remoteHead = await _gitOutput(['rev-parse', 'FETCH_HEAD'], root);
      final localHead = await _gitOutput(['rev-parse', 'HEAD'], root);
      if (remoteHead != localHead) {
        _fail(
          'Local branch "$branch" is out of sync with origin/$branch.',
          hint: 'Run "git pull" to synchronize before releasing.',
        );
      }
    }
  }
}

/// Verifies that the specified tags do not already exist locally or on remote.
Future<void> _checkTagsAvailable(String root, List<String> tags) async {
  for (final tag in tags) {
    final local = await _gitOutput(['tag', '--list', tag], root);
    if (local.isNotEmpty) {
      _fail(
        'Local tag already exists: $tag',
        hint: 'Please bump to a higher version.',
      );
    }

    final remotes = await _gitOutput(['remote'], root);
    if (remotes.contains('origin')) {
      final remoteResult = await Process.run('git', [
        'ls-remote',
        '--tags',
        'origin',
        'refs/tags/$tag',
      ], workingDirectory: root);
      if (remoteResult.exitCode == 0) {
        final remoteOut = (remoteResult.stdout as String).trim();
        if (remoteOut.isNotEmpty) {
          _fail(
            'Remote tag already exists on origin: $tag',
            hint: 'Please bump to a higher version.',
          );
        }
      }
    }
  }
}

// ── Changelog Generation ──────────────────────────────────────────────────────

/// Attempts to invoke Claude CLI to generate refined release bullet points.
Future<String?> _claudeBullets(String prompt, String workingDirectory) async {
  try {
    final result = await Process.run('claude', [
      '-p',
      prompt,
      '--output-format',
      'text',
    ], workingDirectory: workingDirectory);
    if (result.exitCode != 0) return null;

    final output = (result.stdout as String).trim();
    final lines = output.split('\n');
    if (lines.isEmpty || lines.any((line) => !line.startsWith('- '))) {
      return null;
    }
    return output;
  } on ProcessException {
    return null;
  }
}

/// Generates or updates `CHANGELOG.md` and `RELEASE_NOTES.md` from git commits.
Future<void> _generateChangelog(String version, String root) async {
  stdout.writeln('  Generating CHANGELOG.md and RELEASE_NOTES.md...');

  final lastTagResult = await Process.run('git', [
    'describe',
    '--tags',
    '--abbrev=0',
    'HEAD',
  ], workingDirectory: root);
  final lastTag = lastTagResult.exitCode == 0
      ? (lastTagResult.stdout as String).trim()
      : '';

  final logArgs = [
    'log',
    if (lastTag.isNotEmpty) '$lastTag..HEAD',
    '--pretty=format:%s',
  ];
  final logResult = await Process.run('git', logArgs, workingDirectory: root);
  if (logResult.exitCode != 0) {
    throw StateError('Cannot read git commits: ${logResult.stderr}');
  }

  final commits = (logResult.stdout as String).trim();
  final subjects = commits.isEmpty
      ? <String>['Maintenance and stability improvements.']
      : commits
            .split('\n')
            .map((line) => line.trim())
            .where((line) => line.isNotEmpty && !line.startsWith('Merge '))
            .toList();

  final fallbackBullets = subjects.isEmpty
      ? '- Maintenance and stability improvements.'
      : subjects.map((s) => '- $s').join('\n');

  final now = DateTime.now();
  final date =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

  final changelogFile = File('$root/CHANGELOG.md');
  final existingChangelog = changelogFile.existsSync()
      ? await changelogFile.readAsString()
      : '';

  final entryPattern = RegExp(
    '^##\\s+\\[?v?${RegExp.escape(version)}\\]?(?:\\s|\$)',
    multiLine: true,
  );
  final entryExists = entryPattern.hasMatch(existingChangelog);

  final tempDir = await Directory(root).createTemp('.release-notes-');
  try {
    final aiPrompt =
        'Summarize these git commit messages as user-friendly, concise release notes '
        'bullet points in English for a Dart package. Output only lines beginning with "- ". '
        'Do not output titles or Markdown headers.\n\n$commits';

    final aiBullets = await _claudeBullets(aiPrompt, tempDir.path);
    final finalBullets = aiBullets ?? fallbackBullets;

    if (!entryExists) {
      final newEntry = '## $version - $date\n\n$finalBullets\n\n';
      final updatedContent = '$newEntry$existingChangelog';
      final staged = File('${tempDir.path}/CHANGELOG.md')
        ..writeAsStringSync(updatedContent);
      await staged.rename(changelogFile.path);
      stdout.writeln('  $_green✓ CHANGELOG.md updated$_reset');
    } else {
      stdout.writeln('  ${_dim}Existing CHANGELOG.md entry preserved.$_reset');
    }

    final releaseNotesFile = File('$root/RELEASE_NOTES.md');
    final releaseNotesContent =
        '# Release Notes v$version ($date)\n\n$finalBullets\n';
    final stagedNotes = File('${tempDir.path}/RELEASE_NOTES.md')
      ..writeAsStringSync(releaseNotesContent);
    await stagedNotes.rename(releaseNotesFile.path);
    stdout.writeln('  $_green✓ RELEASE_NOTES.md generated$_reset');
  } finally {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  }
}

// ── CLI Help ──────────────────────────────────────────────────────────────────

void _printHelp() {
  stdout.writeln('');
  _printBanner(
    title: 'Dart Profanity — Release CLI',
    subtitle: 'Automated Package Release Workflow',
  );
  stdout.writeln('''
${_bold}USAGE:$_reset
  ./scripts/release/release.sh [options]
  dart run scripts/release/release.dart [options]

${_bold}OPTIONS:$_reset
  $_cyan-h, --help$_reset        Show this help message
  $_cyan--dry-run$_reset         Perform pre-flight checks without committing or tagging
''');
}

// ── Main Entrypoint ───────────────────────────────────────────────────────────

Future<void> main(List<String> arguments) async {
  _setupSigintHandler();

  if (arguments.contains('--help') || arguments.contains('-h')) {
    _printHelp();
    return;
  }

  final isDryRun = arguments.contains('--dry-run');

  final gitRootResult = await Process.run('git', [
    'rev-parse',
    '--show-toplevel',
  ]);
  if (gitRootResult.exitCode != 0) {
    _fail('No Git repository found. Please run within a git repository.');
  }
  final root = (gitRootResult.stdout as String).trim();

  final pubspec = bumper.readPubspec(root);
  final curVersion = pubspec.version;

  stdout.writeln('');
  _printBanner(
    title: '🚀 Dart Profanity — Release CLI',
    subtitle: 'Current package version: $curVersion',
  );

  // ── 1. Select Version Bump ──────────────────────────────────────────────────

  final nextPatch = curVersion.bump(bumper.BumpType.patch);
  final nextMinor = curVersion.bump(bumper.BumpType.minor);
  final nextMajor = curVersion.bump(bumper.BumpType.major);

  final bumpChoice = await _ask(
    'Select version bump type:',
    [
      'patch    $_dim→ $nextPatch (bug fixes & minor tweaks)$_reset',
      'minor    $_dim→ $nextMinor (new features, backward compatible)$_reset',
      'major    $_dim→ $nextMajor (breaking API changes)$_reset',
      'custom   $_dim→ Enter explicit semver$_reset',
      'none     $_dim→ Keep $curVersion (pre-flight checks only)$_reset',
    ],
    step: '1/3',
    defaultChoice: 0,
  );

  final bumpTypeNames = ['patch', 'minor', 'major', 'custom', 'none'];
  final selectedBumpType = bumpTypeNames[bumpChoice];

  bumper.PackageVersion targetVersion;
  if (selectedBumpType == 'custom') {
    targetVersion = await _readCustomVersion('Enter new version:', curVersion);
  } else if (selectedBumpType == 'none') {
    targetVersion = curVersion;
  } else {
    final bumpEnum = switch (selectedBumpType) {
      'major' => bumper.BumpType.major,
      'minor' => bumper.BumpType.minor,
      _ => bumper.BumpType.patch,
    };
    targetVersion = curVersion.bump(bumpEnum);
  }

  final shouldPublish = selectedBumpType != 'none' && !isDryRun;
  final releaseTag = 'v$targetVersion';

  // ── 2. Summary Confirmation ─────────────────────────────────────────────────

  stdout.writeln('');
  _printCard('📋 Release Summary', {
    'Current Version:': '$_dim$curVersion$_reset',
    'Target Version:': '$_green$targetVersion$_reset',
    'Tag to Create:': shouldPublish
        ? '$_green$releaseTag$_reset'
        : '${_dim}none$_reset',
    'Pre-flight:': '${_cyan}format, analyze, test, pub dry-run$_reset',
    'Git Push:': shouldPublish
        ? '${_cyan}commit & push to origin$_reset'
        : '${_dim}skipped$_reset',
  });

  if (!await _confirm('▶ Start release workflow?', defaultValue: true)) {
    stdout.writeln('\n  ${_yellow}Release cancelled.$_reset\n');
    exit(0);
  }

  // Pre-release Git checks
  if (shouldPublish) {
    await _checkGitState(root, publishing: true);
    await _checkTagsAvailable(root, [releaseTag]);
  }

  // ── 3. Pre-Flight Verification ──────────────────────────────────────────────

  final totalSteps = 4 + (shouldPublish ? 3 : 0);
  var currentStep = 1;

  stdout.writeln(
    '\n$_cyan[$currentStep/$totalSteps]$_reset 🎨 ${_bold}Checking Code Formatting$_reset',
  );
  _timerStart();
  final formatLog = '${Directory.systemTemp.path}/profanity_release_format.log';
  if (!await _runSilent(
    'dart',
    ['format', '--output=none', '--set-exit-if-changed', '.'],
    cwd: root,
    logFile: formatLog,
  )) {
    _fail(
      'Code format check failed. Run "dart format ." to fix formatting issues.',
    );
  }
  stdout.writeln('  $_green✓ Formatting clean$_reset');
  _timerEnd();
  currentStep++;

  stdout.writeln(
    '\n$_cyan[$currentStep/$totalSteps]$_reset 🔍 ${_bold}Running Static Analysis$_reset',
  );
  _timerStart();
  final analyzeLog =
      '${Directory.systemTemp.path}/profanity_release_analyze.log';
  if (!await _runSilent(
    'dart',
    ['analyze', '--fatal-infos', '--fatal-warnings'],
    cwd: root,
    logFile: analyzeLog,
  )) {
    _fail('Static analysis reported issues. Fix errors before releasing.');
  }
  stdout.writeln('  $_green✓ Static analysis clean$_reset');
  _timerEnd();
  currentStep++;

  stdout.writeln(
    '\n$_cyan[$currentStep/$totalSteps]$_reset 🧪 ${_bold}Running Unit Tests$_reset',
  );
  _timerStart();
  final testLog = '${Directory.systemTemp.path}/profanity_release_test.log';
  if (!await _runSilent('dart', ['test'], cwd: root, logFile: testLog)) {
    _fail('Unit tests failed. Ensure all tests pass before releasing.');
  }
  stdout.writeln('  $_green✓ All tests passed$_reset');
  _timerEnd();
  currentStep++;

  stdout.writeln(
    '\n$_cyan[$currentStep/$totalSteps]$_reset 📦 ${_bold}Validating Package (pub publish --dry-run)$_reset',
  );
  _timerStart();
  final pubDryRunLog =
      '${Directory.systemTemp.path}/profanity_release_pub_dryrun.log';
  if (!await _runSilent(
    'dart',
    ['pub', 'publish', '--dry-run'],
    cwd: root,
    logFile: pubDryRunLog,
  )) {
    _fail(
      'pub publish dry-run failed. Check pubspec package metadata or dependencies.',
    );
  }
  stdout.writeln('  $_green✓ Package verification passed$_reset');
  _timerEnd();
  currentStep++;

  // If dry-run or no bump, we finish here
  if (!shouldPublish) {
    stdout.writeln(
      '\n  $_green✅ All pre-flight checks passed successfully!$_reset\n',
    );
    return;
  }

  // ── 4. Apply Version Bump ───────────────────────────────────────────────────

  stdout.writeln(
    '\n$_cyan[$currentStep/$totalSteps]$_reset 📝 ${_bold}Updating pubspec.yaml$_reset',
  );
  _timerStart();
  bumper.updatePubspecVersion(
    packagePath: root,
    argument: targetVersion.toString(),
  );
  stdout.writeln(
    '  $_green✓ Version updated to $targetVersion in pubspec.yaml$_reset',
  );
  _timerEnd();
  currentStep++;

  // ── 5. Generate Changelog & Release Notes ────────────────────────────────────

  stdout.writeln(
    '\n$_cyan[$currentStep/$totalSteps]$_reset 📋 ${_bold}Generating Changelog & Release Notes$_reset',
  );
  _timerStart();
  await _generateChangelog(targetVersion.toString(), root);
  _timerEnd();
  currentStep++;

  // ── 6. Git Commit, Tag & Push ────────────────────────────────────────────────

  stdout.writeln(
    '\n$_cyan[$currentStep/$totalSteps]$_reset 🚀 ${_bold}Committing & Pushing Release Tag$_reset',
  );
  _timerStart();

  await _runGit([
    'add',
    'pubspec.yaml',
    'CHANGELOG.md',
    if (File('$root/RELEASE_NOTES.md').existsSync()) 'RELEASE_NOTES.md',
  ], root);

  await _runGit(['commit', '-m', 'release: v$targetVersion'], root);
  await _runGit(['tag', '-a', releaseTag, '-m', 'Release $releaseTag'], root);

  final branch = await _gitOutput(['branch', '--show-current'], root);
  final remotes = await _gitOutput(['remote'], root);

  if (remotes.contains('origin')) {
    stdout.writeln('  Pushing $branch and $releaseTag to origin...');
    await _runGit(['push', 'origin', branch], root);
    await _runGit(['push', 'origin', releaseTag], root);
    stdout.writeln(
      '  $_green✓ Pushed branch $branch and tag $releaseTag to origin$_reset',
    );
  } else {
    stdout.writeln(
      '  $_yellow⚠️  No remote "origin" found. Tag $releaseTag created locally.$_reset',
    );
  }
  _timerEnd();

  // ── 7. Optional Publish to pub.dev ──────────────────────────────────────────

  final publishNow = await _confirm(
    'Do you want to publish $targetVersion to pub.dev right now?',
    defaultValue: false,
  );

  if (publishNow) {
    stdout.writeln('\n🚀 ${_bold}Publishing to pub.dev...$_reset');
    final published = await _runStreaming('dart', [
      'pub',
      'publish',
    ], cwd: root);
    if (published) {
      stdout.writeln(
        '\n  $_green🎉 Successfully published $targetVersion to pub.dev!$_reset',
      );
    } else {
      stdout.writeln('\n  $_red❌ Publishing failed or was cancelled.$_reset');
    }
  }

  // ── Final Release Card ──────────────────────────────────────────────────────

  stdout.writeln('');
  _printCard('🎉 Release Complete!', {
    'Released Version:': '$_green$targetVersion$_reset',
    'Git Tag:': '$_green$releaseTag$_reset',
    'Changelog:': '${_cyan}CHANGELOG.md & RELEASE_NOTES.md$_reset',
  });
  stdout.writeln('');
}
