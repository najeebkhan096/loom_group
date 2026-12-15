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

  test('the shopper app never depends on admin code', () {
    final shopperFiles = [
      File('lib/main.dart'),
      File('lib/app.dart'),
      ...dartFilesIn('lib/core'),
      ...dartFilesIn('lib/features/products'),
      ...dartFilesIn('lib/features/account'),
      ...dartFilesIn('lib/features/orders'),
    ];

    final found = violations(shopperFiles, const [
      '/admin/',
      'admin_auth/',
      'catalogue_admin/',
      'order_admin/',
      'main_admin',
    ]);

    expect(found, isEmpty, reason: 'Admin code must not ship to shoppers.');
  });

  test('features never depend on an app shell', () {
    final featureFiles = dartFilesIn('lib/features');

    final found = violations(featureFiles, const [
      '/admin/',
      'admin_app.dart',
      '/app.dart',
      'main.dart',
      'main_admin.dart',
    ]);

    expect(found, isEmpty, reason: 'Shells compose features, not the reverse.');
  });

  test(
    'only the data layer, dependency setup and entry points use Firebase',
    () {
      bool mayUseFirebase(File file) {
        final path = file.path.replaceAll(r'\', '/');
        return path.contains('/data/') ||
            path.endsWith('_dependencies.dart') ||
            path == 'lib/core/di/injection_container.dart' ||
            path.startsWith('lib/core/firebase/') ||
            path == 'lib/main.dart' ||
            path == 'lib/main_admin.dart' ||
            path == 'lib/firebase_options.dart';
      }

      final found = violations(
        dartFilesIn('lib').where((file) => !mayUseFirebase(file)),
        const [
          'package:firebase',
          'package:cloud_firestore',
          'package:google_sign_in',
        ],
      );

      expect(
        found,
        isEmpty,
        reason: 'Domain and presentation must not know the backend.',
      );
    },
  );

  test('no local database package is resolved, even transitively', () {
    final resolvedPackages = RegExp(r'^  ([a-z0-9_]+):$', multiLine: true)
        .allMatches(File('pubspec.lock').readAsStringSync())
        .map((match) => match.group(1)!);

    const bannedPrefixes = [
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

    expect(
      banned,
      isEmpty,
      reason: 'Firestore is the only store; it has its own offline cache.',
    );
  });
}
