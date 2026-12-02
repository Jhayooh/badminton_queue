import 'dart:async';
import 'dart:io';

import 'package:badminton_queue_db/badminton_queue_db.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final databaseDirectoryProvider = FutureProvider<Directory>(
  (ref) => getApplicationSupportDirectory(),
  retry: (_, _) => null,
);

/// Opens one database per app scope and owns it until that scope is disposed.
final databaseProvider = FutureProvider<CourtQueueDatabase>((ref) async {
  final directory = await ref.watch(databaseDirectoryProvider.future);
  if (!ref.mounted) {
    throw StateError('The database provider was disposed before opening.');
  }

  final file = File.fromUri(directory.uri.resolve('court_queue.sqlite'));
  final database = CourtQueueDatabase(NativeDatabase(file));
  Future<void>? closing;
  Future<void> close() => closing ??= database.close();
  ref.onDispose(() => unawaited(close()));

  try {
    // Drift opens lazily. Run a query so opening and migration errors surface
    // through the provider before consumers receive the database.
    await database.customSelect('SELECT 1').getSingle();
    return database;
  } catch (_) {
    await close();
    rethrow;
  }
}, retry: (_, _) => null);
