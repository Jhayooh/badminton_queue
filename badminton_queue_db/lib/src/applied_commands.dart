import 'package:drift/drift.dart';

import '../badminton_queue_db.dart';

/// Claims an ID inside the transaction that applies its command.
Future<bool> claimCommand(CourtQueueDatabase db, String cmdId) async {
  final claimed = await db
      .into(db.appliedCommands)
      .insertReturningOrNull(
        AppliedCommandsCompanion.insert(cmdId: cmdId),
        mode: InsertMode.insertOrIgnore,
      );
  return claimed != null;
}
