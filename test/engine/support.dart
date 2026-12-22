import 'dart:io';

import 'package:grocery_store_kids_game/data/content_loader.dart';
import 'package:grocery_store_kids_game/game_engine/engine.dart';

GameContent? _c;
Future<GameContent> realContent() async => _c ??= await loadContent((p) => File(p).readAsString());
