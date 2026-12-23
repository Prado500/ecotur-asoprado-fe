// Quality gate for the Ecotur-ASOPRADO client (AGENTS.md, section 7).
//
// Runs three deterministic steps and exits with a non-zero code if any fails:
//   1. format   -> dart format --output=none --set-exit-if-changed lib test tool
//   2. analysis -> flutter analyze
//   3. tests    -> flutter test
//
// Usage (from the repository root):
//   dart tool/check.dart             full gate
//   dart tool/check.dart --no-tests  skip the test step while iterating
//
// A step whose tool is missing fails: it never passes without having run.
import 'dart:convert';
import 'dart:io';

/// Outcome of one gate step: its name, whether it passed and a one-line detail.
class StepResult {
  const StepResult(this.name, this.passed, this.detail);

  final String name;
  final bool passed;
  final String detail;
}

const _lenientUtf8 = Utf8Codec(allowMalformed: true);

/// Runs [executable] and returns its exit code and combined output.
///
/// A tool that cannot be started is reported as exit code 127, so the step
/// that needed it fails instead of passing silently.
Future<(int, String)> _run(String executable, List<String> arguments) async {
  stdout.writeln('\n\$ $executable ${arguments.join(' ')}');
  try {
    final result = await Process.run(
      executable,
      arguments,
      runInShell: true,
      stdoutEncoding: _lenientUtf8,
      stderrEncoding: _lenientUtf8,
    );
    final output = '${result.stdout}${result.stderr}';
    stdout.write(output);
    return (result.exitCode, output);
  } on ProcessException catch (error) {
    stdout.writeln('Could not start $executable: ${error.message}');
    return (127, '');
  }
}

/// Step 1: every Dart file under lib, test and tool is already formatted.
Future<StepResult> _checkFormat() async {
  final (code, output) = await _run(Platform.resolvedExecutable, [
    'format',
    '--output=none',
    '--set-exit-if-changed',
    'lib',
    'test',
    'tool',
  ]);
  final changed = RegExp(
    r'^Changed ',
    multiLine: true,
  ).allMatches(output).length;
  return StepResult('format', code == 0, '$changed files need formatting');
}

/// Step 2: the analyzer reports no errors, warnings or infos.
Future<StepResult> _checkAnalysis() async {
  final (code, output) = await _run('flutter', ['analyze']);
  // `flutter analyze` separates the fields of an issue with " - " on Windows
  // and with " • " on every other system, and the CI runs on Linux.
  int count(String severity) =>
      RegExp('^\\s*$severity [-•] ', multiLine: true).allMatches(output).length;
  final errors = count('error');
  final warnings = count('warning');
  final infos = count('info');
  return StepResult(
    'analysis',
    code == 0,
    '${errors + warnings + infos} issues: '
        '$errors errors, $warnings warnings, $infos infos',
  );
}

/// Step 3: the whole test suite passes.
Future<StepResult> _checkTests() async {
  final (code, output) = await _run('flutter', ['test']);
  final progress = RegExp(r'\+(\d+)(?: ~\d+)?(?: -(\d+))?:').allMatches(output);
  final passed = progress.isEmpty ? '?' : progress.last.group(1)!;
  final failed = progress.isEmpty ? '?' : (progress.last.group(2) ?? '0');
  return StepResult('tests', code == 0, '$passed passed, $failed failed');
}

Future<void> main(List<String> arguments) async {
  final skipTests = arguments.contains('--no-tests');
  final results = <StepResult>[
    await _checkFormat(),
    await _checkAnalysis(),
    if (!skipTests) await _checkTests(),
  ];

  stdout.writeln('\n==================== RESUMEN ====================');
  for (final result in results) {
    final verdict = result.passed ? 'PASS' : 'FAIL';
    stdout.writeln('${result.name.padRight(9)} $verdict  (${result.detail})');
  }
  if (skipTests) {
    stdout.writeln('tests     SKIP  (--no-tests)');
  }
  final gatePassed = results.every((result) => result.passed);
  stdout.writeln('=================================================');
  stdout.writeln('COMPUERTA: ${gatePassed ? 'PASS' : 'FAIL'}');
  exitCode = gatePassed ? 0 : 1;
}
