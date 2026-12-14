import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the Clean Architecture dependency rule automatically, so a stray
/// import is caught by CI instead of by a code reviewer.
void main() {
  final importPattern = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

  List<String> importsOf(File file) => file
      .readAsLinesSync()
      .map(importPattern.firstMatch)
      .whereType<RegExpMatch>()
      .map((match) => match.group(1)!)
      .toList();

  Iterable<File> dartFilesIn(String path) {
    final directory = Directory(path);
    if (!directory.existsSync()) return const [];
    return directory
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
  }

  /// Returns "file -> import" pairs that match any forbidden fragment.
  List<String> violations(Iterable<File> files, List<String> forbidden) => [
    for (final file in files)
      for (final import in importsOf(file))
        if (forbidden.any(import.contains)) '${file.path} -> $import',
  ];

  test('domain layer depends on no framework, data layer or backend SDK', () {
    final domainFiles = Directory('lib/features')
        .listSync()
        .whereType<Directory>()
        .expand((feature) => dartFilesIn('${feature.path}/domain'));

    final found = violations(domainFiles, const [
      'package:flutter/',
      '/data/',
      '/presentation/',
      'package:dio',
      'package:cloud_firestore',
      'package:firebase',
    ]);

    expect(found, isEmpty, reason: 'Domain must stay pure Dart.');
  });

  test('core error, result and JSON helpers stay pure Dart', () {
    final files = [
      ...dartFilesIn('lib/core/errors'),
      File('lib/core/utils/result.dart'),
      File('lib/core/utils/json_reader.dart'),
    ];

    expect(violations(files, const ['package:flutter/']), isEmpty);
  });

  test('BLoCs depend on pure-Dart bloc, never on Flutter', () {
    final blocFiles = Directory('lib/features')
        .listSync()
        .whereType<Directory>()
        .expand((feature) => dartFilesIn('${feature.path}/presentation/bloc'));

    expect(violations(blocFiles, const ['package:flutter']), isEmpty);
  });

  test('presentation layer never reaches into the data layer', () {
    final presentationFiles = Directory('lib/features')
        .listSync()
        .whereType<Directory>()
        .expand((feature) => dartFilesIn('${feature.path}/presentation'));

    expect(violations(presentationFiles, const ['/data/']), isEmpty);
  });

  test('no Firebase or database package is resolved, even transitively', () {
    final resolvedPackages = RegExp(r'^  ([a-z0-9_]+):$', multiLine: true)
        .allMatches(File('pubspec.lock').readAsStringSync())
        .map((match) => match.group(1)!);

    const bannedPrefixes = [
      'firebase',
      'cloud_firestore',
      'sqflite',
      'sqlite',
      'hive',
      'isar',
      'drift',
      'objectbox',
    ];

    final banned = resolvedPackages.where(
      (name) => bannedPrefixes.any(name.startsWith),
    );

    expect(banned, isEmpty, reason: 'Phase 1 must not use a database.');
  });
}
