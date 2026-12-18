// The dependency rule of Clean Architecture, checked on the import lines of lib/:
//
//   presentation → domain ← data
//
// The domain layer is plain Dart and knows nothing of the other two; screens and
// blocs never reach into the data layer; only di.dart knows the implementations.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _features = ['auth', 'settings', 'catalog', 'booking', 'chat', 'owner'];

/// Every import of every Dart file under lib/: 'catalog/domain/slot.dart' → its import URIs.
Map<String, List<String>> _imports() {
  final result = <String, List<String>>{};
  final directive = RegExp(r"^import '([^']+)'", multiLine: true);
  for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart')) continue;
    final path = file.path.replaceAll(r'\', '/').substring('lib/'.length);
    result[path] = [for (final match in directive.allMatches(file.readAsStringSync())) match.group(1)!];
  }
  return result;
}

/// "file imports uri" for every import of [files] that [forbidden] matches.
List<String> _violations(Map<String, List<String>> files, bool Function(String uri) forbidden) => [
      for (final entry in files.entries)
        for (final uri in entry.value)
          if (forbidden(uri)) '${entry.key} imports $uri',
    ];

void main() {
  final imports = _imports();
  Map<String, List<String>> layer(String name) => {
        for (final e in imports.entries)
          if (e.key.contains('/$name/')) e.key: e.value
      };

  test('every feature has the three layers', () {
    for (final feature in _features) {
      for (final layer in ['data', 'domain', 'presentation']) {
        expect(Directory('lib/$feature/$layer').existsSync(), isTrue, reason: 'lib/$feature/$layer');
      }
    }
  });

  test('the domain layer is plain Dart: no Flutter, no HTTP, no storage, no other layer', () {
    final outside = RegExp(r'^package:(flutter|flutter_bloc|go_router|get_it|http|shared_preferences)/');
    final otherLayers = RegExp(r'/(data|presentation)/|^package:ai_clinic/(app|routes|shared|di)');
    expect(layer('domain'), isNotEmpty);
    expect(_violations(layer('domain'), (uri) => outside.hasMatch(uri) || otherLayers.hasMatch(uri)), isEmpty);
  });

  test('the data layer does not know the screens, the blocs, the router or the service locator', () {
    final forbidden =
        RegExp(r'/presentation/|^package:ai_clinic/(app|routes|shared|di)|^package:(flutter_bloc|go_router|get_it)/');
    expect(layer('data'), isNotEmpty);
    expect(_violations(layer('data'), forbidden.hasMatch), isEmpty);
  });

  test('only di.dart reaches into the data layer and the HTTP client', () {
    final others = {
      for (final e in imports.entries)
        if (!e.key.contains('/data/') && e.key != 'di.dart' && !e.key.startsWith('core/')) e.key: e.value,
    };
    final forbidden = RegExp(r'/data/|^package:ai_clinic/core/api_client\.dart$|^package:(http|shared_preferences)/');
    expect(_violations(others, forbidden.hasMatch), isEmpty);
  });

  test('blocs and cubits depend on use cases, not on repositories', () {
    final blocs = {
      for (final e in layer('presentation').entries)
        if (e.key.endsWith('_bloc.dart') || e.key.endsWith('_cubit.dart')) e.key: e.value,
    };
    expect(blocs, hasLength(10));
    expect(_violations(blocs, (uri) => uri.endsWith('_repository.dart')), isEmpty);
  });
}
