import 'package:drift/drift.dart';

enum ChapterStatus {
  /// Known to exist, body not fetched yet.
  pending,

  /// Body stored locally.
  downloaded,

  /// Behind a paywall/gem lock this account cannot open.
  locked,

  /// Listed but the site has not published it yet.
  notReleased,

  /// Fetched and failed; [Chapters.lastError] says why.
  failed,

  /// User told the queue to leave it alone.
  skipped,
}

enum JobStatus { queued, running, paused, completed, failed, cancelled }

/// Why a running job stopped needing the user.
enum JobBlocker { none, login, challenge }

enum AccountStatus { loggedOut, loggedIn, expired }

@DataClassName('NovelRow')
class Novels extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Which [NovelSource] owns this novel, e.g. `royalroad`.
  TextColumn get sourceId => text()();

  /// Stable per-source identifier — RoyalRoad's fiction id, wtr-lab's raw id.
  TextColumn get sourceKey => text()();

  TextColumn get title => text()();
  TextColumn get author => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get coverUrl => text().nullable()();
  TextColumn get url => text()();

  /// Directory this novel's PDFs live in, under the library root.
  ///
  /// Derived from the title once, at insert, and then never changed — so a
  /// retitled novel keeps its existing files instead of orphaning them in a
  /// folder nothing points at any more.
  TextColumn get folderName => text().withDefault(const Constant(''))();

  /// Chapter count the source last advertised. May run ahead of the rows in
  /// [Chapters] when a sync has not happened yet.
  IntColumn get advertisedChapters => integer().withDefault(const Constant(0))();

  /// Chapters per generated PDF. Kept per novel so a 2000-chapter web serial
  /// and a 40-chapter novella can be grouped differently.
  IntColumn get chaptersPerVolume => integer().withDefault(const Constant(50))();

  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {sourceId, sourceKey},
      ];
}

@DataClassName('ChapterRow')
class Chapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get novelId =>
      integer().references(Novels, #id, onDelete: KeyAction.cascade)();

  /// 1-based position in the novel. The ordering key everywhere.
  IntColumn get position => integer()();

  /// Source's own chapter identifier, used to build the fetch request.
  TextColumn get sourceChapterKey => text()();

  TextColumn get title => text()();
  TextColumn get url => text().nullable()();

  IntColumn get status => intEnum<ChapterStatus>()
      .withDefault(Constant(ChapterStatus.pending.index))();

  /// Sanitised HTML: a restricted subset of p/br/em/strong/h1-6/blockquote/hr.
  /// Null until downloaded.
  TextColumn get body => text().nullable()();

  IntColumn get charCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get downloadedAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  /// How many times the queue has failed on this chapter. Used to give up
  /// rather than loop forever on a genuinely broken page.
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {novelId, position},
      ];
}

@DataClassName('VolumeRow')
class Volumes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get novelId =>
      integer().references(Novels, #id, onDelete: KeyAction.cascade)();

  /// 1-based volume number.
  IntColumn get number => integer()();

  /// Inclusive chapter positions covered by this PDF.
  IntColumn get startPosition => integer()();
  IntColumn get endPosition => integer()();

  TextColumn get pdfPath => text().nullable()();
  IntColumn get pageCount => integer().withDefault(const Constant(0))();
  IntColumn get byteSize => integer().withDefault(const Constant(0))();
  DateTimeColumn get builtAt => dateTime().nullable()();

  /// Set when the chapters underneath changed after the PDF was written, so
  /// the UI can offer a rebuild.
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  /// Last page the reader was on, so reopening resumes in place.
  IntColumn get lastReadPage => integer().withDefault(const Constant(1))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {novelId, number},
      ];
}

@DataClassName('JobRow')
class Jobs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get novelId =>
      integer().references(Novels, #id, onDelete: KeyAction.cascade)();

  IntColumn get status =>
      intEnum<JobStatus>().withDefault(Constant(JobStatus.queued.index))();
  IntColumn get blocker =>
      intEnum<JobBlocker>().withDefault(Constant(JobBlocker.none.index))();

  /// Inclusive chapter positions this job covers.
  IntColumn get startPosition => integer()();
  IntColumn get endPosition => integer()();

  /// Next position to attempt. Checkpointed after every chapter so an Android
  /// foreground-service kill costs at most one chapter of progress.
  IntColumn get cursor => integer()();

  /// Idle gap between one chapter finishing and the next request, in ms.
  IntColumn get delayMs => integer().withDefault(const Constant(3000))();

  /// Build the volume PDFs as the job completes each one.
  BoolColumn get autoBuildPdf => boolean().withDefault(const Constant(true))();

  IntColumn get doneCount => integer().withDefault(const Constant(0))();
  IntColumn get failedCount => integer().withDefault(const Constant(0))();
  IntColumn get skippedCount => integer().withDefault(const Constant(0))();

  TextColumn get lastError => text().nullable()();

  /// Where the user should be sent to unblock the job (login or challenge).
  TextColumn get blockerUrl => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('AccountRow')
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get sourceId => text()();
  TextColumn get username => text().withDefault(const Constant(''))();

  /// Display name the site reported after a successful login.
  TextColumn get displayName => text().nullable()();

  IntColumn get status => intEnum<AccountStatus>()
      .withDefault(Constant(AccountStatus.loggedOut.index))();

  /// Whether a password is held in the OS keychain for silent re-login.
  BoolColumn get hasStoredPassword =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get lastVerifiedAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {sourceId},
      ];
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
