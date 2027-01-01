import 'dart:io';

/// Enforces Pouchy's tiered coverage policy from `coverage/lcov.info`:
/// - Excludes generated files (`*.g.dart`, `app_localizations*.dart`) and thin
///   entry/theme glue so we never pad metrics with brittle tests.
/// - Enforces **100% line coverage** on all mandatory domain, utility, and
///   database logic files.
void main() {
  final lcovFile = File('coverage/lcov.info');
  if (!lcovFile.existsSync()) {
    stderr.writeln(
      'ERROR: coverage/lcov.info not found. Run `flutter test --coverage`.',
    );
    exit(1);
  }

  final records = _parseLcov(lcovFile.readAsLinesSync());
  var totalHit = 0;
  var totalFound = 0;
  final failures = <String>[];

  stdout.writeln('\n=== Pouchy Coverage Report ===');
  stdout.writeln(
    '${'File'.padRight(58)} ${'Lines'.padLeft(10)} ${'Pct'.padLeft(8)}  Tier',
  );
  stdout.writeln('-' * 92);

  for (final entry
      in records.entries.toList()..sort((a, b) => a.key.compareTo(b.key))) {
    final path = entry.key;
    if (_isExcluded(path)) continue;

    final hit = entry.value.$1;
    final found = entry.value.$2;
    totalHit += hit;
    totalFound += found;

    final pct = found == 0 ? 100.0 : (hit / found) * 100.0;
    final mandatory = _isMandatory100(path);
    final tier = mandatory ? '100% REQ' : 'tracked';

    stdout.writeln(
      '${path.padRight(58)} ${'$hit/$found'.padLeft(10)} '
      '${pct.toStringAsFixed(1).padLeft(7)}%  $tier',
    );

    if (mandatory && hit < found) {
      failures.add('$path ($hit/$found = ${pct.toStringAsFixed(1)}%)');
    }
  }

  final overall = totalFound == 0 ? 100.0 : (totalHit / totalFound) * 100.0;
  stdout.writeln('-' * 92);
  stdout.writeln(
    '${'TOTAL (excluding generated/glue)'.padRight(58)} '
    '${'$totalHit/$totalFound'.padLeft(10)} ${overall.toStringAsFixed(1).padLeft(7)}%',
  );

  if (failures.isNotEmpty) {
    stderr.writeln('\nFAILED: Mandatory 100% coverage violated in:');
    for (final f in failures) {
      stderr.writeln('  - $f');
    }
    exit(1);
  }

  stdout.writeln(
    '\nPASSED: All mandatory domain, utility, and database files have 100.0% coverage.',
  );
}

bool _isExcluded(String p) =>
    p.endsWith('.g.dart') ||
    p.contains('lib/l10n/app_localizations') ||
    p == 'lib/main.dart' ||
    p == 'lib/core/database/tables.dart' ||
    p.startsWith('lib/core/theme/');

bool _isMandatory100(String p) =>
    p.startsWith('lib/core/utils/') ||
    p.startsWith('lib/core/database/') ||
    p.startsWith('lib/core/backup/') ||
    p.contains('/domain/') ||
    p.contains('/data/');

Map<String, (int hit, int found)> _parseLcov(List<String> lines) {
  final result = <String, (int, int)>{};
  String? current;
  var hit = 0;
  var found = 0;

  for (final line in lines) {
    if (line.startsWith('SF:')) {
      current = line.substring(3).replaceAll(r'\', '/');
      hit = 0;
      found = 0;
    } else if (line.startsWith('DA:')) {
      final parts = line.substring(3).split(',');
      found++;
      if (int.parse(parts[1]) > 0) hit++;
    } else if (line == 'end_of_record' && current != null) {
      result[current] = (hit, found);
      current = null;
    }
  }
  return result;
}
