import 'dart:io';

/// Updates `version:` in `pubspec.yaml` to `<semver>+<buildNumber>` and prints
/// the exact Git commit and SemVer tag commands to publish a release.
///
/// Usage: `dart run tool/bump_version.dart 0.2.0 2`
void main(List<String> args) {
  if (args.isEmpty || args.length > 2) {
    stderr.writeln(
      'Usage: dart run tool/bump_version.dart <semver> [buildNumber]',
    );
    exit(64);
  }

  final semver = args[0].replaceFirst(RegExp(r'^v'), '');
  final semverPattern = RegExp(r'^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$');
  if (!semverPattern.hasMatch(semver)) {
    stderr.writeln(
      'Invalid SemVer "$semver". Expected format like 0.2.0 or 1.0.0-rc.1.',
    );
    exit(64);
  }

  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    stderr.writeln('pubspec.yaml not found in current working directory.');
    exit(1);
  }

  final content = pubspec.readAsStringSync();
  final match = RegExp(
    r'^version:\s*([^\s+]+)(?:\+(\d+))?$',
    multiLine: true,
  ).firstMatch(content);
  if (match == null) {
    stderr.writeln('Could not locate version: line in pubspec.yaml.');
    exit(1);
  }

  final currentBuild = int.tryParse(match.group(2) ?? '0') ?? 0;
  final nextBuild = args.length == 2
      ? int.tryParse(args[1]) ?? -1
      : currentBuild + 1;
  if (nextBuild <= 0) {
    stderr.writeln('Build number must be a positive integer.');
    exit(64);
  }

  final updated = content.replaceFirst(
    match.group(0)!,
    'version: $semver+$nextBuild',
  );
  pubspec.writeAsStringSync(updated);

  stdout.writeln('Updated pubspec.yaml -> version: $semver+$nextBuild');
  stdout.writeln('');
  stdout.writeln('Next steps to cut and publish the release tag:');
  stdout.writeln('  1. Update CHANGELOG.md for v$semver');
  stdout.writeln('  2. git add pubspec.yaml CHANGELOG.md');
  stdout.writeln('  3. git commit -m "chore(release): v$semver"');
  stdout.writeln('  4. git tag -a v$semver -m "Release v$semver"');
  stdout.writeln('  5. git push origin develop --follow-tags');
}
