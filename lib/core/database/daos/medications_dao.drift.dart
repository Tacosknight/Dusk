// dart format width=80
// ignore_for_file: type=lint
part of 'medications_dao.dart';

mixin _$MedicationsDaoMixin on DatabaseAccessor<AppDatabase> {
  $MedicationsTable get medications => attachedDatabase.medications;
  $MedicationLogsTable get medicationLogs => attachedDatabase.medicationLogs;
  $CrisisMedicationsTable get crisisMedications =>
      attachedDatabase.crisisMedications;
  MedicationsDaoManager get managers => MedicationsDaoManager(this);
}

class MedicationsDaoManager {
  final _$MedicationsDaoMixin _db;
  MedicationsDaoManager(this._db);
  $$MedicationsTableTableManager get medications =>
      $$MedicationsTableTableManager(_db.attachedDatabase, _db.medications);
  $$MedicationLogsTableTableManager get medicationLogs =>
      $$MedicationLogsTableTableManager(
          _db.attachedDatabase, _db.medicationLogs);
  $$CrisisMedicationsTableTableManager get crisisMedications =>
      $$CrisisMedicationsTableTableManager(
          _db.attachedDatabase, _db.crisisMedications);
}
