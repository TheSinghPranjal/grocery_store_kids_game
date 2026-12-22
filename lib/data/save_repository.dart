import 'dart:convert';
import 'dart:io';

import '../game_engine/engine.dart';

const saveVersion = 2;

/// Each entry upgrades a save from its key to the next version.
final Map<int, Json Function(Json)> migrations = {
  // Version 1 stored a list of finished missions without stars.
  1: (s) {
    final out = {...s};
    final done = (out.remove('completedMissions') as List? ?? const []).cast<String>();
    out['missionStars'] = {for (final id in done) id: 1, ...?(out['missionStars'] as Map?)?.cast<String, dynamic>()};
    return out;
  },
};

Json migrate(Json state, int from) {
  for (var v = from; v < saveVersion; v++) {
    state = migrations[v]?.call(state) ?? state;
  }
  return state;
}

enum LoadOutcome { fresh, loaded, recovered }

class LoadedGame {
  const LoadedGame(this.state, this.outcome);
  final GameState state;
  final LoadOutcome outcome;
}

abstract interface class SaveRepository {
  Future<LoadedGame> load(GameContent content);
  Future<void> save(GameState state);
}

/// `save.json` with a backup; see docs/architecture/persistence.md.
class FileSaveRepository implements SaveRepository {
  FileSaveRepository(this.directory);
  final Directory directory;
  Future<void> _queue = Future.value();

  File _file(String n) => File('${directory.path}/$n');

  @override
  Future<LoadedGame> load(GameContent content) async {
    for (final name in const ['save.json', 'save.bak']) {
      final f = _file(name);
      if (!await f.exists()) continue;
      try {
        final raw = jsonDecode(await f.readAsString()) as Json;
        final version = raw['version'] as int;
        if (version > saveVersion) await f.copy(_file('save.v$version').path);
        final state = GameState.fromJson(migrate((raw['state'] as Map).cast<String, dynamic>(), version), content);
        return LoadedGame(state, name == 'save.json' ? LoadOutcome.loaded : LoadOutcome.recovered);
      } catch (_) {
        // Unreadable: keep a copy for diagnosis and try the backup.
        await f.copy(_file('save.corrupt').path);
      }
    }
    return LoadedGame(GameState.fresh(content), LoadOutcome.fresh);
  }

  /// Writes are queued so two saves can never interleave.
  @override
  Future<void> save(GameState state) {
    final next = _queue.then((_) => _write(state));
    _queue = next.catchError((_) {});
    return next;
  }

  Future<void> _write(GameState state) async {
    await directory.create(recursive: true);
    final tmp = _file('save.tmp');
    await tmp.writeAsString(jsonEncode({'version': saveVersion, 'savedAt': DateTime.now().toIso8601String(), 'state': state.toJson()}), flush: true);
    final main = _file('save.json');
    if (await main.exists() && await _readable(main)) await main.rename(_file('save.bak').path);
    await tmp.rename(main.path);
  }

  Future<bool> _readable(File f) async {
    try {
      return (jsonDecode(await f.readAsString()) as Map).containsKey('state');
    } catch (_) {
      return false;
    }
  }
}
