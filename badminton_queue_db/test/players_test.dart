import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  test('stores and reads player profiles in memory', () async {
    final db = CourtQueueDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    const firstId = '00000000-0000-4000-8000-000000000001';
    const secondId = '00000000-0000-4000-8000-000000000002';

    await db
        .into(db.players)
        .insert(
          PlayersCompanion.insert(id: firstId, name: 'Alex', skillLevel: 1),
        );
    await db
        .into(db.players)
        .insert(
          PlayersCompanion.insert(
            id: secondId,
            name: 'Bea',
            skillLevel: 4,
            avatarPath: const Value('avatars/bea.png'),
          ),
        );

    final profiles = {
      for (final player in await db.select(db.players).get()) player.id: player,
    };
    expect(profiles, {
      firstId: const Player(id: firstId, name: 'Alex', skillLevel: 1),
      secondId: const Player(
        id: secondId,
        name: 'Bea',
        skillLevel: 4,
        avatarPath: 'avatars/bea.png',
      ),
    });
  });
}
