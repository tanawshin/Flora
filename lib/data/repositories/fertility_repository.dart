import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/flora_exceptions.dart';
import '../../core/utils/date_utils.dart';
import '../../fertility/fertility_models.dart';
import '../database/app_database.dart';

/// Repository managing daily BBT, cervical mucus, LH ovulation test, and
/// ovulation-symptom observations with offline-first persistence and tombstones.
class FertilityRepository {
  FertilityRepository(this._db);

  final AppDatabase _db;
  static const Uuid _uuid = Uuid();

  FertilityObservationModel _mapRow(FertilityObservation row) {
    return FertilityObservationModel(
      id: row.id,
      date: FloraDateUtils.parseIsoDate(row.date),
      bbtValue: row.bbtValue,
      bbtUnit: BbtUnit.fromKey(row.bbtUnit),
      bbtMeasurementTime: row.bbtMeasurementTime,
      cervicalMucus: CervicalMucusType.fromKey(row.cervicalMucus),
      cervicalMucusCustom: row.cervicalMucusCustom,
      ovulationTestResult: OvulationTestResult.fromKey(row.ovulationTestResult),
      ovulationSymptoms:
          FertilityObservationModel.decodeSymptoms(row.ovulationSymptomsJson),
      notes: row.notes,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  Stream<List<FertilityObservationModel>> watchAllObservations() {
    return (_db.select(_db.fertilityObservations)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch()
        .map((rows) => rows.map(_mapRow).toList());
  }

  Future<List<FertilityObservationModel>> getAllObservations() async {
    final rows = await (_db.select(_db.fertilityObservations)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    return rows.map(_mapRow).toList();
  }

  Future<FertilityObservationModel?> getObservationForDate(DateTime date) async {
    final iso = FloraDateUtils.toIsoDate(date);
    final row = await (_db.select(_db.fertilityObservations)
          ..where((t) => t.date.equals(iso) & t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  /// Creates or updates a single day's fertility observation.
  /// If an active row already exists for [date] and [id] is omitted, updates it
  /// in place so each date maintains one clean record.
  Future<FertilityObservationModel> saveObservation({
    String? id,
    required DateTime date,
    double? bbtValue,
    BbtUnit bbtUnit = BbtUnit.celsius,
    String? bbtMeasurementTime,
    CervicalMucusType? cervicalMucus,
    String? cervicalMucusCustom,
    OvulationTestResult? ovulationTestResult,
    List<OvulationSymptomType> ovulationSymptoms = const [],
    String? notes,
  }) async {
    final normalizedDate = FloraDateUtils.dateOnly(date);
    if (FloraDateUtils.isFutureDate(normalizedDate)) {
      throw const FutureDateNotAllowedException();
    }
    final isoDate = FloraDateUtils.toIsoDate(normalizedDate);
    final now = DateTime.now().toUtc();

    final cleanTime = (bbtMeasurementTime?.trim().isEmpty ?? true)
        ? null
        : bbtMeasurementTime!.trim();
    final cleanCustomMucus =
        cervicalMucus == CervicalMucusType.custom &&
                (cervicalMucusCustom?.trim().isNotEmpty ?? false)
            ? cervicalMucusCustom!.trim()
            : null;
    final cleanNotes = (notes?.trim().isEmpty ?? true) ? null : notes!.trim();

    FertilityObservation? existing;
    if (id != null) {
      existing = await (_db.select(_db.fertilityObservations)
            ..where((t) => t.id.equals(id))
            ..limit(1))
          .getSingleOrNull();
    }
    existing ??= await (_db.select(_db.fertilityObservations)
          ..where((t) => t.date.equals(isoDate) & t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();

    final targetId = existing?.id ?? id ?? _uuid.v4();

    if (existing == null) {
      await _db.into(_db.fertilityObservations).insert(
            FertilityObservationsCompanion.insert(
              id: targetId,
              date: isoDate,
              bbtValue: Value(bbtValue),
              bbtUnit: Value(bbtUnit.storageKey),
              bbtMeasurementTime: Value(cleanTime),
              cervicalMucus: Value(cervicalMucus?.storageKey),
              cervicalMucusCustom: Value(cleanCustomMucus),
              ovulationTestResult: Value(ovulationTestResult?.storageKey),
              ovulationSymptomsJson: Value(
                FertilityObservationModel.encodeSymptoms(ovulationSymptoms),
              ),
              notes: Value(cleanNotes),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.fertilityObservations)
            ..where((t) => t.id.equals(targetId)))
          .write(
        FertilityObservationsCompanion(
          date: Value(isoDate),
          bbtValue: Value(bbtValue),
          bbtUnit: Value(bbtUnit.storageKey),
          bbtMeasurementTime: Value(cleanTime),
          cervicalMucus: Value(cervicalMucus?.storageKey),
          cervicalMucusCustom: Value(cleanCustomMucus),
          ovulationTestResult: Value(ovulationTestResult?.storageKey),
          ovulationSymptomsJson: Value(
            FertilityObservationModel.encodeSymptoms(ovulationSymptoms),
          ),
          notes: Value(cleanNotes),
          updatedAt: Value(now),
          deletedAt: const Value(null),
        ),
      );
    }

    final saved = await (_db.select(_db.fertilityObservations)
          ..where((t) => t.id.equals(targetId))
          ..limit(1))
        .getSingle();
    return _mapRow(saved);
  }

  /// Soft-deletes an observation with a sync tombstone.
  Future<void> deleteObservation(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.fertilityObservations)
          ..where((t) => t.id.equals(id)))
        .write(
      FertilityObservationsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }
}
