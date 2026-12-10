import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

part 'offline_database.g.dart';

class PublishedResultCache extends Table {
  TextColumn get resultId => text()();
  TextColumn get courseCode => text()();
  TextColumn get courseTitle => text()();
  RealColumn get creditUnits => real()();
  TextColumn get letterGrade => text().nullable()();
  RealColumn get gradePoint => real().nullable()();
  TextColumn get publishedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {resultId};
}

class SyncMetadata extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get lastSyncedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [PublishedResultCache, SyncMetadata])
class OfflineDatabase extends _$OfflineDatabase {
  OfflineDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<void> replacePublishedResults(List<PublishedResultCacheCompanion> rows) async {
    await transaction(() async {
      await delete(publishedResultCache).go();
      await batch((batch) => batch.insertAll(publishedResultCache, rows));
      await into(syncMetadata).insertOnConflictUpdate(
        SyncMetadataCompanion(
          id: const Value(1),
          lastSyncedAt: Value(DateTime.now().toUtc().toIso8601String()),
        ),
      );
    });
  }

  Future<DateTime?> getLastSyncTime() async {
    final row = await (select(syncMetadata)..where((table) => table.id.equals(1))).getSingleOrNull();
    if (row == null) return null;
    return DateTime.tryParse(row.lastSyncedAt);
  }

  Future<List<PublishedResultCacheData>> getPublishedResults() {
    return select(publishedResultCache).get();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    if (!Platform.isAndroid && !Platform.isIOS && !Platform.isLinux && !Platform.isMacOS && !Platform.isWindows) {
      throw UnsupportedError('No local cache platform is available.');
    }
    final directory = await getApplicationDocumentsDirectory();
    return NativeDatabase.createInBackground(File('${directory.path}/edutrack_offline.sqlite'));
  });
}
