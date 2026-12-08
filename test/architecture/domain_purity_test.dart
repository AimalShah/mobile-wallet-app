import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the Dependency Rule (SRS `SI-01`, acceptance criterion `AC-07`).
///
/// Clean Architecture is only worth anything if it is checked mechanically —
/// a single `import 'package:flutter/material.dart'` inside a use case
/// silently destroys the testability of the domain layer. These tests fail
/// the build when the boundary is crossed.
void main() {
  final libRoot = Directory('lib');

  List<File> dartFilesUnder(String segment) => libRoot
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => f.path.contains('/$segment/'))
      .toList();

  List<String> importLines(File file) => file
      .readAsStringSync()
      .split('\n')
      .where((line) => line.trimLeft().startsWith('import '))
      .toList();

  group('Domain layer purity', () {
    final domainFiles = dartFilesUnder('domain');

    test('the domain layer actually exists and is populated', () {
      expect(domainFiles, isNotEmpty,
          reason: 'Expected entities, use cases and repository contracts '
              'under lib/**/domain/');
    });

    test('never imports Flutter', () {
      final offenders = <String>[];
      for (final file in domainFiles) {
        for (final line in importLines(file)) {
          if (line.contains('package:flutter/')) {
            offenders.add('${file.path}: $line');
          }
        }
      }
      expect(offenders, isEmpty,
          reason: 'Domain code must be pure Dart so it can be unit-tested '
              'without a Flutter binding.\n${offenders.join('\n')}');
    });

    test('never imports a package outside its own feature and core', () {
      final offenders = <String>[];
      for (final file in domainFiles) {
        for (final line in importLines(file)) {
          final isRelative = line.contains("import '");
          final isPackage = line.contains("import 'package:mobile_wallet_app/");
          if (!isRelative && !isPackage) {
            offenders.add('${file.path}: $line');
          }
        }
      }
      expect(offenders, isEmpty,
          reason: 'Domain may only depend on its own feature and core/.\n'
              '${offenders.join('\n')}');
    });

    test('never reaches into the data or presentation layers', () {
      final offenders = <String>[];
      for (final file in domainFiles) {
        for (final line in importLines(file)) {
          final importsData =
              line.contains('/data/') || line.contains('../data');
          final importsPresentation = line.contains('/presentation/');
          if (importsData || importsPresentation) {
            offenders.add('${file.path}: $line');
          }
        }
      }
      expect(offenders, isEmpty,
          reason: 'Dependencies must point inward only — the domain defines '
              'repository contracts, it never imports their implementations.\n'
              '${offenders.join('\n')}');
    });
  });

  group('Presentation layer boundaries', () {
    final presentationFiles = dartFilesUnder('presentation');

    test('presentation never imports a data-layer file directly', () {
      final offenders = <String>[];
      for (final file in presentationFiles) {
        for (final line in importLines(file)) {
          if (line.contains('/data/')) {
            offenders.add('${file.path}: $line');
          }
        }
      }
      expect(offenders, isEmpty,
          reason: 'Presentation must reach the backend through use cases, '
              'never through data sources.\n${offenders.join('\n')}');
    });
  });

  group('Layer independence', () {
    test('core never imports from a feature', () {
      final coreFiles = libRoot
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => f.path.contains('lib/core/'))
          .toList();

      final offenders = <String>[];
      for (final file in coreFiles) {
        for (final line in importLines(file)) {
          if (line.contains('package:mobile_wallet_app/features/')) {
            offenders.add('${file.path}: $line');
          }
        }
      }
      expect(offenders, isEmpty,
          reason: 'Shared infrastructure must not depend on feature code.\n'
              '${offenders.join('\n')}');
      expect(coreFiles, isNotEmpty);
    });
  });
}
