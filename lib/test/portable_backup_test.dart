import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamer/services/stats_backup_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = StatsBackupService.instance;
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() async {
    final directory = await Directory.systemTemp.createTemp('teamer_test_');
    messenger.setMockMethodCallHandler(channel, (_) async => directory.path);
    addTearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      await directory.delete(recursive: true);
    });
  });

  Map<String, Object?> fixture(int version) => {
    'formatVersion': version,
    'createdAt': '2026-12-01T10:00:00',
    'kind': 'manual',
    'playerCount': 1,
    'gameCount': 1,
    'players': [
      {
        'id': 7,
        'name': 'Jörg',
        'status': 1,
        'position': 1,
        'team': 0,
        'winRate': 0.5,
        'wins': 1,
        'losses': 1,
        'attendance': 2,
      },
    ],
    'games': [
      {'id': 3, 'name': 'Test', 'teamA': '[7]', 'teamB': '[]', 'teamBWon': 0},
    ],
    if (version >= 2) ...{
      'settings': [
        {'key': 'themeMode', 'value': 'dark'},
      ],
      'event': {
        'id': 1,
        'title': 'Turnier',
        'imagePath': 'backup:event_image',
        'markdownText': 'Übung',
        'link': '',
      },
      'eventImage': {'extension': '.jpg', 'base64': '/9j/2Q=='},
    },
    if (version >= 3) 'savedTeams': {'id': 1, 'team_a': '[7]', 'team_b': '[]'},
  };

  for (final version in [1, 2, 3]) {
    test(
      'Dateiimport und Export erhalten alle Daten aus Version $version',
      () async {
        final original = fixture(version);
        final backup = await service.importBackupBytes(
          utf8.encode(jsonEncode(original)),
        );
        expect(backup.formatVersion, version);
        final exported = await service.exportBackupBytes(backup);
        expect(jsonDecode(utf8.decode(exported)), original);
        await service.deleteBackup(backup);
        expect(await service.listBackups(), isEmpty);
        final copy = await service.importBackupBytes(exported);
        expect(copy.playerCount, 1);
        expect(copy.gameCount, 1);
      },
    );
  }

  test('Ungültige Daten werden nicht als Sicherung abgelegt', () async {
    for (final invalid in [
      fixture(3)..remove('savedTeams'),
      fixture(3)..['savedTeams'] = {'id': 1, 'team_a': '[7]', 'team_b': '[7]'},
      fixture(3)..['gameCount'] = 2,
      fixture(3)..remove('eventImage'),
      fixture(4),
    ]) {
      await expectLater(
        service.importBackupBytes(utf8.encode(jsonEncode(invalid))),
        throwsFormatException,
      );
    }
    expect(await service.listBackups(), isEmpty);
  });
}
