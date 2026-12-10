import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/providers/memory_provider.dart';
import 'package:nex_alexander/services/fact_extractor.dart';
import 'package:nex_alexander/services/memory_store.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('nex_memory_test');
    file = File('${dir.path}/nex_memory.jsonl');
  });

  tearDown(() {
    dir.deleteSync(recursive: true);
  });

  group('MemoryStore', () {
    test('entries survive closing and reopening', () async {
      final a = await MemoryStore.open(file);
      await a.append(MemoryKind.userMessage, 'hello nex');
      await a.append(MemoryKind.nexMessage, 'Hello, Sir.');

      final b = await MemoryStore.open(file);
      expect(b.count, 2);
      expect(b.entries.first.text, 'hello nex');
      expect(b.entries.last.kind, MemoryKind.nexMessage);
    });

    test('ids keep increasing across sessions', () async {
      final a = await MemoryStore.open(file);
      await a.append(MemoryKind.userMessage, 'one');
      final b = await MemoryStore.open(file);
      final e = await b.append(MemoryKind.userMessage, 'two');
      expect(e.id, 2);
    });

    test('a damaged line is skipped and left in the file', () async {
      await file.writeAsString(
          '{"id":1,"t":"2026-12-09T10:00:00.000","k":"userMessage","x":"ok"}\n'
          'not json at all\n');
      final s = await MemoryStore.open(file);
      expect(s.count, 1);
      expect((await file.readAsString()).contains('not json at all'), true);
    });

    test('search finds matching entries, best match first', () async {
      final s = await MemoryStore.open(file);
      await s.append(MemoryKind.userMessage, 'I love pizza');
      await s.append(MemoryKind.userMessage, 'The weather is nice');
      await s.append(MemoryKind.userMessage, 'pizza and pasta tonight');
      final r = s.search('pizza pasta');
      expect(r.first.text, 'pizza and pasta tonight');
      expect(r.length, 2);
    });

    test('call entries are stored and survive reopening', () async {
      final s = await MemoryStore.open(file);
      await s.append(MemoryKind.call, 'Incoming call from +911234567890');
      await s.append(MemoryKind.call, 'Note on a call: wants a quote');
      final reopened = await MemoryStore.open(file);
      expect(reopened.count, 2);
      expect(reopened.entries.every((e) => e.kind == MemoryKind.call), true);
      expect(reopened.search('quote').length, 1);
    });

    test('a changed fact keeps its history', () async {
      final s = await MemoryStore.open(file);
      await s.append(MemoryKind.fact, 'Pune', key: 'location');
      await s.append(MemoryKind.fact, 'Mumbai', key: 'location');
      expect(s.count, 2);
      final current = s.currentFacts();
      expect(current.length, 1);
      expect(current.first.text, 'Mumbai');
    });
  });

  group('FactExtractor', () {
    test('learns a name and stops at the next clause', () {
      final f = FactExtractor.extract('My name is Sam and I like gaming');
      final name = f.firstWhere((x) => x.key == 'name');
      expect(name.value, 'Sam');
    });

    test('learns where the user lives', () {
      final f = FactExtractor.extract('I live in Pune, India');
      expect(f.any((x) => x.key == 'location' && x.value == 'Pune'), true);
    });

    test('likes and remember notes are kept as separate facts', () {
      final f = FactExtractor.extract('I love PC hardware. Remember that my gym day is Monday');
      expect(f.any((x) => x.key.startsWith('likes:')), true);
      expect(
          f.any((x) =>
              x.key.startsWith('note:') && x.value == 'my gym day is Monday'),
          true);
    });

    test('ordinary chat yields no facts', () {
      expect(FactExtractor.extract('What is the weather today?'), isEmpty);
    });
  });

  group('MemoryProvider', () {
    test('records messages and learns facts once', () async {
      final p = MemoryProvider(opener: () => MemoryStore.open(file));
      await p.ready;
      await p.recordUser('My name is Sam');
      await p.recordUser('My name is Sam');
      await p.recordNex('Noted, Sir.');

      // 2 user messages + 1 fact (not repeated) + 1 Nex reply
      expect(p.count, 4);
      expect(p.facts.length, 1);
      expect(p.facts.first.text, 'Sam');

      await p.recordUser('My name is Alex');
      expect(p.facts.first.text, 'Alex');
      // Old value is still in the timeline.
      expect(p.search('Sam').isNotEmpty, true);
    });

    test('reports unavailable when storage cannot open', () async {
      final p = MemoryProvider(opener: () => throw Exception('no storage'));
      await p.ready;
      expect(p.available, false);
      await p.recordUser('hello');
      expect(p.count, 0);
    });
  });
}
