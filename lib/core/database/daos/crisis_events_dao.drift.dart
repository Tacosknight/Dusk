// dart format width=80
// ignore_for_file: type=lint
part of 'crisis_events_dao.dart';

mixin _$CrisisEventsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CrisisEventsTable get crisisEvents => attachedDatabase.crisisEvents;
  $MedicationsTable get medications => attachedDatabase.medications;
  $MedicationLogsTable get medicationLogs => attachedDatabase.medicationLogs;
  $CrisisMedicationsTable get crisisMedications =>
      attachedDatabase.crisisMedications;
  CrisisEventsDaoManager get managers => CrisisEventsDaoManager(this);
}

class CrisisEventsDaoManager {
  final _$CrisisEventsDaoMixin _db;
  CrisisEventsDaoManager(this._db);
  $$CrisisEventsTableTableManager get crisisEvents =>
      $$CrisisEventsTableTableManager(_db.attachedDatabase, _db.crisisEvents);
  $$MedicationsTableTableManager get medications =>
      $$MedicationsTableTableManager(_db.attachedDatabase, _db.medications);
  $$MedicationLogsTableTableManager get medicationLogs =>
      $$MedicationLogsTableTableManager(
          _db.attachedDatabase, _db.medicationLogs);
  $$CrisisMedicationsTableTableManager get crisisMedications =>
      $$CrisisMedicationsTableTableManager(
          _db.attachedDatabase, _db.crisisMedications);
}
