import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

/// Mirrors flutter_basic_kit_library's own dependency stack into the
/// consumer app's pubspec.yaml as explicit, named entries — so pubspec.yaml
/// shows exactly what's bundled (go_router, dio, ...) instead of just this
/// one opaque `flutter_basic_kit_library` line.
///
/// This is the same mirroring mechanism the riverpod_kit/provider_kit/
/// bloc_kit `init` commands use internally; this is the standalone version
/// for projects that only want the basic_kit dependency bundle without one
/// of the state-management architectures.
///
/// Usage (run from your app's project root):
///
/// ```bash
/// dart run flutter_basic_kit_library:init
/// # or, after `dart pub global activate flutter_basic_kit_library`:
/// basic_kit init
/// ```
Future<void> main(List<String> args) async {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    stderr.writeln(
      "✗ No `lib/` directory here. Run this from your Flutter project root.",
    );
    exitCode = 66; // EX_NOINPUT
    return;
  }

  // Self-registration: needed when triggered via the `basic_kit` global
  // executable, which — unlike `dart run flutter_basic_kit_library:init` —
  // doesn't require the package to already be a pubspec dependency. Also
  // makes the pubspec below resolvable on the very first run.
  await _addDependencies({'flutter_basic_kit_library': ''});

  final pubspec = _findOwnPubspec();
  if (pubspec == null) {
    stderr.writeln(
      '✗ Could not locate flutter_basic_kit_library\'s own pubspec.yaml. '
      'Try running `flutter pub get` and then this command again.',
    );
    exitCode = 1;
    return;
  }

  final doc = loadYaml(pubspec.readAsStringSync());
  final runtime = _extractDeps(doc is YamlMap ? doc['dependencies'] : null);
  final dev = _extractDeps(
    doc is YamlMap ? doc['dev_dependencies'] : null,
    denylist: _devDenylist,
  );

  stdout.writeln(
    'flutter_basic_kit_library — syncing dependency stack '
    '(${runtime.length} runtime, ${dev.length} dev)\n',
  );
  await _addDependencies(runtime);
  await _addDependencies(dev, dev: true);

  stdout.writeln(
    '\n✓ Done. pubspec.yaml now lists every bundled package explicitly.',
  );
}

/// Locates flutter_basic_kit_library's own pubspec.yaml through the consumer
/// app's `.dart_tool/package_config.json`. Returns null if it isn't resolved.
File? _findOwnPubspec() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  try {
    final json = jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
    final packages = json['packages'] as List<dynamic>;
    for (final entry in packages.cast<Map<String, dynamic>>()) {
      if (entry['name'] != 'flutter_basic_kit_library') continue;
      var rootUri = entry['rootUri'] as String;
      if (!rootUri.endsWith('/')) rootUri = '$rootUri/';
      final pubspecUri =
          config.absolute.uri.resolve(rootUri).resolve('pubspec.yaml');
      final pubspec = File.fromUri(pubspecUri);
      return pubspec.existsSync() ? pubspec : null;
    }
  } catch (_) {
    // Malformed config — nothing to fall back to here (unlike the
    // architecture kits, there's no separate source-of-truth to mirror).
  }
  return null;
}

/// Turns a pubspec `dependencies`/`dev_dependencies` node into a
/// {name: versionConstraint} map, keeping only simple hosted deps (a version
/// string) and dropping sdk/git/path entries plus anything in [denylist].
Map<String, String> _extractDeps(
  Object? node, {
  Set<String> denylist = const {},
}) {
  final deps = <String, String>{};
  if (node is! YamlMap) return deps;
  node.forEach((key, value) {
    final name = key.toString();
    if (denylist.contains(name)) return;
    if (value is String) deps[name] = value;
  });
  return deps;
}

/// Dev tools every Flutter app already has — skip them so we don't fight the
/// app's own versions.
const _devDenylist = {'flutter_test', 'flutter_lints'};

/// Adds any of [deps] (name → version constraint; empty = unpinned) not
/// already present in `pubspec.yaml`. Never throws — on failure it prints
/// manual instructions so the command still succeeds offline.
Future<void> _addDependencies(
  Map<String, String> deps, {
  bool dev = false,
}) async {
  if (deps.isEmpty) return;
  final label = dev ? 'dev dependencies' : 'dependencies';
  final flag = dev ? '--dev ' : '';
  final pubspec = File('pubspec.yaml');
  final contents = pubspec.existsSync() ? pubspec.readAsStringSync() : '';
  final missing = deps.keys
      .where((p) => !RegExp('^\\s+$p:', multiLine: true).hasMatch(contents))
      .toList();

  if (missing.isEmpty) {
    stdout.writeln('$label already present: ${deps.keys.join(', ')}');
    return;
  }

  final args = [
    for (final p in missing) (deps[p] ?? '').isEmpty ? p : '$p:${deps[p]}',
  ];
  stdout.writeln('Adding $label: ${missing.join(', ')} ...');
  try {
    final result = await Process.run(
      'flutter',
      ['pub', 'add', if (dev) '--dev', ...args],
      runInShell: true,
    );
    if (result.exitCode == 0) {
      stdout.writeln('  ✓ ${missing.join(', ')} added');
    } else {
      stdout.writeln('  ! `flutter pub add` failed:\n${result.stderr}');
      stdout.writeln('  → Add manually: flutter pub add $flag${args.join(' ')}');
    }
  } catch (_) {
    stdout.writeln('  ! Could not run `flutter`.');
    stdout.writeln('  → Add manually: flutter pub add $flag${args.join(' ')}');
  }
}
