import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app_database.dart';
import 'daos/crisis_events_dao.dart';
import 'daos/medications_dao.dart';

part 'database_provider.g.dart';

/// Instance singleton de la base Drift locale (surcouchable dans les tests).
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final AppDatabase db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
MedicationsDao medicationsDao(Ref ref) {
  return ref.watch(appDatabaseProvider).medicationsDao;
}

@Riverpod(keepAlive: true)
CrisisEventsDao crisisEventsDao(Ref ref) {
  return ref.watch(appDatabaseProvider).crisisEventsDao;
}
