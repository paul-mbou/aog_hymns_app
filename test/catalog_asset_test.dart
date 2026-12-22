import 'dart:convert';

import 'package:aog_hymns_app/core/models/harmony_forge_hymn.dart';
import 'package:aog_hymns_app/core/models/lyric.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled ag_hymns.json projects EN/FR lyrics', () async {
    final raw = jsonDecode(await rootBundle.loadString('assets/ag_hymns.json'));
    expect(raw, isA<List>());
    final hymns = (raw as List)
        .map((e) => HarmonyForgeHymn.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    expect(hymns.length, greaterThan(100));

    final en = hymns
        .map((h) => Lyric.fromHarmonyForge(h, false))
        .where((l) => l.availableInEn)
        .where((l) {
          final t = l.songTitle.trim();
          return t.isNotEmpty && t.toLowerCase() != 'untitled';
        })
        .length;
    final fr = hymns
        .map((h) => Lyric.fromHarmonyForge(h, true))
        .where((l) => l.availableInFr)
        .where((l) {
          final t = l.songTitle.trim();
          return t.isNotEmpty && t.toLowerCase() != 'untitled';
        })
        .length;

    expect(en, greaterThan(50));
    expect(fr, greaterThan(50));
  });
}
