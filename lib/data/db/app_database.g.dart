// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $NovelsTable extends Novels with TableInfo<$NovelsTable, NovelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NovelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta(
    'sourceKey',
  );
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'cover_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderNameMeta = const VerificationMeta(
    'folderName',
  );
  @override
  late final GeneratedColumn<String> folderName = GeneratedColumn<String>(
    'folder_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _advertisedChaptersMeta =
      const VerificationMeta('advertisedChapters');
  @override
  late final GeneratedColumn<int> advertisedChapters = GeneratedColumn<int>(
    'advertised_chapters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _chaptersPerVolumeMeta = const VerificationMeta(
    'chaptersPerVolume',
  );
  @override
  late final GeneratedColumn<int> chaptersPerVolume = GeneratedColumn<int>(
    'chapters_per_volume',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(50),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    sourceKey,
    title,
    author,
    description,
    coverUrl,
    url,
    folderName,
    advertisedChapters,
    chaptersPerVolume,
    addedAt,
    lastSyncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'novels';
  @override
  VerificationContext validateIntegrity(
    Insertable<NovelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('source_key')) {
      context.handle(
        _sourceKeyMeta,
        sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKeyMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('cover_url')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('folder_name')) {
      context.handle(
        _folderNameMeta,
        folderName.isAcceptableOrUnknown(data['folder_name']!, _folderNameMeta),
      );
    }
    if (data.containsKey('advertised_chapters')) {
      context.handle(
        _advertisedChaptersMeta,
        advertisedChapters.isAcceptableOrUnknown(
          data['advertised_chapters']!,
          _advertisedChaptersMeta,
        ),
      );
    }
    if (data.containsKey('chapters_per_volume')) {
      context.handle(
        _chaptersPerVolumeMeta,
        chaptersPerVolume.isAcceptableOrUnknown(
          data['chapters_per_volume']!,
          _chaptersPerVolumeMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, sourceKey},
  ];
  @override
  NovelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NovelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      sourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_key'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_url'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      folderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_name'],
      )!,
      advertisedChapters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}advertised_chapters'],
      )!,
      chaptersPerVolume: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapters_per_volume'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
    );
  }

  @override
  $NovelsTable createAlias(String alias) {
    return $NovelsTable(attachedDatabase, alias);
  }
}

class NovelRow extends DataClass implements Insertable<NovelRow> {
  final int id;

  /// Which [NovelSource] owns this novel, e.g. `royalroad`.
  final String sourceId;

  /// Stable per-source identifier — RoyalRoad's fiction id, wtr-lab's raw id.
  final String sourceKey;
  final String title;
  final String author;
  final String description;
  final String? coverUrl;
  final String url;

  /// Directory this novel's PDFs live in, under the library root.
  ///
  /// Derived from the title once, at insert, and then never changed — so a
  /// retitled novel keeps its existing files instead of orphaning them in a
  /// folder nothing points at any more.
  final String folderName;

  /// Chapter count the source last advertised. May run ahead of the rows in
  /// [Chapters] when a sync has not happened yet.
  final int advertisedChapters;

  /// Chapters per generated PDF. Kept per novel so a 2000-chapter web serial
  /// and a 40-chapter novella can be grouped differently.
  final int chaptersPerVolume;
  final DateTime addedAt;
  final DateTime? lastSyncedAt;
  const NovelRow({
    required this.id,
    required this.sourceId,
    required this.sourceKey,
    required this.title,
    required this.author,
    required this.description,
    this.coverUrl,
    required this.url,
    required this.folderName,
    required this.advertisedChapters,
    required this.chaptersPerVolume,
    required this.addedAt,
    this.lastSyncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<String>(sourceId);
    map['source_key'] = Variable<String>(sourceKey);
    map['title'] = Variable<String>(title);
    map['author'] = Variable<String>(author);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || coverUrl != null) {
      map['cover_url'] = Variable<String>(coverUrl);
    }
    map['url'] = Variable<String>(url);
    map['folder_name'] = Variable<String>(folderName);
    map['advertised_chapters'] = Variable<int>(advertisedChapters);
    map['chapters_per_volume'] = Variable<int>(chaptersPerVolume);
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    return map;
  }

  NovelsCompanion toCompanion(bool nullToAbsent) {
    return NovelsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      sourceKey: Value(sourceKey),
      title: Value(title),
      author: Value(author),
      description: Value(description),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      url: Value(url),
      folderName: Value(folderName),
      advertisedChapters: Value(advertisedChapters),
      chaptersPerVolume: Value(chaptersPerVolume),
      addedAt: Value(addedAt),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
    );
  }

  factory NovelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NovelRow(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      sourceKey: serializer.fromJson<String>(json['sourceKey']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String>(json['author']),
      description: serializer.fromJson<String>(json['description']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      url: serializer.fromJson<String>(json['url']),
      folderName: serializer.fromJson<String>(json['folderName']),
      advertisedChapters: serializer.fromJson<int>(json['advertisedChapters']),
      chaptersPerVolume: serializer.fromJson<int>(json['chaptersPerVolume']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<String>(sourceId),
      'sourceKey': serializer.toJson<String>(sourceKey),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String>(author),
      'description': serializer.toJson<String>(description),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'url': serializer.toJson<String>(url),
      'folderName': serializer.toJson<String>(folderName),
      'advertisedChapters': serializer.toJson<int>(advertisedChapters),
      'chaptersPerVolume': serializer.toJson<int>(chaptersPerVolume),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
    };
  }

  NovelRow copyWith({
    int? id,
    String? sourceId,
    String? sourceKey,
    String? title,
    String? author,
    String? description,
    Value<String?> coverUrl = const Value.absent(),
    String? url,
    String? folderName,
    int? advertisedChapters,
    int? chaptersPerVolume,
    DateTime? addedAt,
    Value<DateTime?> lastSyncedAt = const Value.absent(),
  }) => NovelRow(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    sourceKey: sourceKey ?? this.sourceKey,
    title: title ?? this.title,
    author: author ?? this.author,
    description: description ?? this.description,
    coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
    url: url ?? this.url,
    folderName: folderName ?? this.folderName,
    advertisedChapters: advertisedChapters ?? this.advertisedChapters,
    chaptersPerVolume: chaptersPerVolume ?? this.chaptersPerVolume,
    addedAt: addedAt ?? this.addedAt,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
  );
  NovelRow copyWithCompanion(NovelsCompanion data) {
    return NovelRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceKey: data.sourceKey.present ? data.sourceKey.value : this.sourceKey,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      description: data.description.present
          ? data.description.value
          : this.description,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      url: data.url.present ? data.url.value : this.url,
      folderName: data.folderName.present
          ? data.folderName.value
          : this.folderName,
      advertisedChapters: data.advertisedChapters.present
          ? data.advertisedChapters.value
          : this.advertisedChapters,
      chaptersPerVolume: data.chaptersPerVolume.present
          ? data.chaptersPerVolume.value
          : this.chaptersPerVolume,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NovelRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('description: $description, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('url: $url, ')
          ..write('folderName: $folderName, ')
          ..write('advertisedChapters: $advertisedChapters, ')
          ..write('chaptersPerVolume: $chaptersPerVolume, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    sourceKey,
    title,
    author,
    description,
    coverUrl,
    url,
    folderName,
    advertisedChapters,
    chaptersPerVolume,
    addedAt,
    lastSyncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NovelRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.sourceKey == this.sourceKey &&
          other.title == this.title &&
          other.author == this.author &&
          other.description == this.description &&
          other.coverUrl == this.coverUrl &&
          other.url == this.url &&
          other.folderName == this.folderName &&
          other.advertisedChapters == this.advertisedChapters &&
          other.chaptersPerVolume == this.chaptersPerVolume &&
          other.addedAt == this.addedAt &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class NovelsCompanion extends UpdateCompanion<NovelRow> {
  final Value<int> id;
  final Value<String> sourceId;
  final Value<String> sourceKey;
  final Value<String> title;
  final Value<String> author;
  final Value<String> description;
  final Value<String?> coverUrl;
  final Value<String> url;
  final Value<String> folderName;
  final Value<int> advertisedChapters;
  final Value<int> chaptersPerVolume;
  final Value<DateTime> addedAt;
  final Value<DateTime?> lastSyncedAt;
  const NovelsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceKey = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.description = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.url = const Value.absent(),
    this.folderName = const Value.absent(),
    this.advertisedChapters = const Value.absent(),
    this.chaptersPerVolume = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
  });
  NovelsCompanion.insert({
    this.id = const Value.absent(),
    required String sourceId,
    required String sourceKey,
    required String title,
    this.author = const Value.absent(),
    this.description = const Value.absent(),
    this.coverUrl = const Value.absent(),
    required String url,
    this.folderName = const Value.absent(),
    this.advertisedChapters = const Value.absent(),
    this.chaptersPerVolume = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
  }) : sourceId = Value(sourceId),
       sourceKey = Value(sourceKey),
       title = Value(title),
       url = Value(url);
  static Insertable<NovelRow> custom({
    Expression<int>? id,
    Expression<String>? sourceId,
    Expression<String>? sourceKey,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? description,
    Expression<String>? coverUrl,
    Expression<String>? url,
    Expression<String>? folderName,
    Expression<int>? advertisedChapters,
    Expression<int>? chaptersPerVolume,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? lastSyncedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (sourceKey != null) 'source_key': sourceKey,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (description != null) 'description': description,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (url != null) 'url': url,
      if (folderName != null) 'folder_name': folderName,
      if (advertisedChapters != null) 'advertised_chapters': advertisedChapters,
      if (chaptersPerVolume != null) 'chapters_per_volume': chaptersPerVolume,
      if (addedAt != null) 'added_at': addedAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
    });
  }

  NovelsCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceId,
    Value<String>? sourceKey,
    Value<String>? title,
    Value<String>? author,
    Value<String>? description,
    Value<String?>? coverUrl,
    Value<String>? url,
    Value<String>? folderName,
    Value<int>? advertisedChapters,
    Value<int>? chaptersPerVolume,
    Value<DateTime>? addedAt,
    Value<DateTime?>? lastSyncedAt,
  }) {
    return NovelsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      sourceKey: sourceKey ?? this.sourceKey,
      title: title ?? this.title,
      author: author ?? this.author,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      url: url ?? this.url,
      folderName: folderName ?? this.folderName,
      advertisedChapters: advertisedChapters ?? this.advertisedChapters,
      chaptersPerVolume: chaptersPerVolume ?? this.chaptersPerVolume,
      addedAt: addedAt ?? this.addedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (folderName.present) {
      map['folder_name'] = Variable<String>(folderName.value);
    }
    if (advertisedChapters.present) {
      map['advertised_chapters'] = Variable<int>(advertisedChapters.value);
    }
    if (chaptersPerVolume.present) {
      map['chapters_per_volume'] = Variable<int>(chaptersPerVolume.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NovelsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('description: $description, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('url: $url, ')
          ..write('folderName: $folderName, ')
          ..write('advertisedChapters: $advertisedChapters, ')
          ..write('chaptersPerVolume: $chaptersPerVolume, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTable extends Chapters
    with TableInfo<$ChaptersTable, ChapterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _novelIdMeta = const VerificationMeta(
    'novelId',
  );
  @override
  late final GeneratedColumn<int> novelId = GeneratedColumn<int>(
    'novel_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES novels (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceChapterKeyMeta = const VerificationMeta(
    'sourceChapterKey',
  );
  @override
  late final GeneratedColumn<String> sourceChapterKey = GeneratedColumn<String>(
    'source_chapter_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ChapterStatus, int> status =
      GeneratedColumn<int>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(ChapterStatus.pending.index),
      ).withConverter<ChapterStatus>($ChaptersTable.$converterstatus);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _charCountMeta = const VerificationMeta(
    'charCount',
  );
  @override
  late final GeneratedColumn<int> charCount = GeneratedColumn<int>(
    'char_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    novelId,
    position,
    sourceChapterKey,
    title,
    url,
    status,
    body,
    charCount,
    downloadedAt,
    lastError,
    attempts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('novel_id')) {
      context.handle(
        _novelIdMeta,
        novelId.isAcceptableOrUnknown(data['novel_id']!, _novelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_novelIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('source_chapter_key')) {
      context.handle(
        _sourceChapterKeyMeta,
        sourceChapterKey.isAcceptableOrUnknown(
          data['source_chapter_key']!,
          _sourceChapterKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceChapterKeyMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('char_count')) {
      context.handle(
        _charCountMeta,
        charCount.isAcceptableOrUnknown(data['char_count']!, _charCountMeta),
      );
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {novelId, position},
  ];
  @override
  ChapterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      novelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}novel_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      sourceChapterKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_chapter_key'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      status: $ChaptersTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}status'],
        )!,
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      ),
      charCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}char_count'],
      )!,
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ChapterStatus, int, int> $converterstatus =
      const EnumIndexConverter<ChapterStatus>(ChapterStatus.values);
}

class ChapterRow extends DataClass implements Insertable<ChapterRow> {
  final int id;
  final int novelId;

  /// 1-based position in the novel. The ordering key everywhere.
  final int position;

  /// Source's own chapter identifier, used to build the fetch request.
  final String sourceChapterKey;
  final String title;
  final String? url;
  final ChapterStatus status;

  /// Sanitised HTML: a restricted subset of p/br/em/strong/h1-6/blockquote/hr.
  /// Null until downloaded.
  final String? body;
  final int charCount;
  final DateTime? downloadedAt;
  final String? lastError;

  /// How many times the queue has failed on this chapter. Used to give up
  /// rather than loop forever on a genuinely broken page.
  final int attempts;
  const ChapterRow({
    required this.id,
    required this.novelId,
    required this.position,
    required this.sourceChapterKey,
    required this.title,
    this.url,
    required this.status,
    this.body,
    required this.charCount,
    this.downloadedAt,
    this.lastError,
    required this.attempts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['novel_id'] = Variable<int>(novelId);
    map['position'] = Variable<int>(position);
    map['source_chapter_key'] = Variable<String>(sourceChapterKey);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    {
      map['status'] = Variable<int>(
        $ChaptersTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    map['char_count'] = Variable<int>(charCount);
    if (!nullToAbsent || downloadedAt != null) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['attempts'] = Variable<int>(attempts);
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      novelId: Value(novelId),
      position: Value(position),
      sourceChapterKey: Value(sourceChapterKey),
      title: Value(title),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      status: Value(status),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      charCount: Value(charCount),
      downloadedAt: downloadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(downloadedAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      attempts: Value(attempts),
    );
  }

  factory ChapterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterRow(
      id: serializer.fromJson<int>(json['id']),
      novelId: serializer.fromJson<int>(json['novelId']),
      position: serializer.fromJson<int>(json['position']),
      sourceChapterKey: serializer.fromJson<String>(json['sourceChapterKey']),
      title: serializer.fromJson<String>(json['title']),
      url: serializer.fromJson<String?>(json['url']),
      status: $ChaptersTable.$converterstatus.fromJson(
        serializer.fromJson<int>(json['status']),
      ),
      body: serializer.fromJson<String?>(json['body']),
      charCount: serializer.fromJson<int>(json['charCount']),
      downloadedAt: serializer.fromJson<DateTime?>(json['downloadedAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      attempts: serializer.fromJson<int>(json['attempts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'novelId': serializer.toJson<int>(novelId),
      'position': serializer.toJson<int>(position),
      'sourceChapterKey': serializer.toJson<String>(sourceChapterKey),
      'title': serializer.toJson<String>(title),
      'url': serializer.toJson<String?>(url),
      'status': serializer.toJson<int>(
        $ChaptersTable.$converterstatus.toJson(status),
      ),
      'body': serializer.toJson<String?>(body),
      'charCount': serializer.toJson<int>(charCount),
      'downloadedAt': serializer.toJson<DateTime?>(downloadedAt),
      'lastError': serializer.toJson<String?>(lastError),
      'attempts': serializer.toJson<int>(attempts),
    };
  }

  ChapterRow copyWith({
    int? id,
    int? novelId,
    int? position,
    String? sourceChapterKey,
    String? title,
    Value<String?> url = const Value.absent(),
    ChapterStatus? status,
    Value<String?> body = const Value.absent(),
    int? charCount,
    Value<DateTime?> downloadedAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    int? attempts,
  }) => ChapterRow(
    id: id ?? this.id,
    novelId: novelId ?? this.novelId,
    position: position ?? this.position,
    sourceChapterKey: sourceChapterKey ?? this.sourceChapterKey,
    title: title ?? this.title,
    url: url.present ? url.value : this.url,
    status: status ?? this.status,
    body: body.present ? body.value : this.body,
    charCount: charCount ?? this.charCount,
    downloadedAt: downloadedAt.present ? downloadedAt.value : this.downloadedAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    attempts: attempts ?? this.attempts,
  );
  ChapterRow copyWithCompanion(ChaptersCompanion data) {
    return ChapterRow(
      id: data.id.present ? data.id.value : this.id,
      novelId: data.novelId.present ? data.novelId.value : this.novelId,
      position: data.position.present ? data.position.value : this.position,
      sourceChapterKey: data.sourceChapterKey.present
          ? data.sourceChapterKey.value
          : this.sourceChapterKey,
      title: data.title.present ? data.title.value : this.title,
      url: data.url.present ? data.url.value : this.url,
      status: data.status.present ? data.status.value : this.status,
      body: data.body.present ? data.body.value : this.body,
      charCount: data.charCount.present ? data.charCount.value : this.charCount,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterRow(')
          ..write('id: $id, ')
          ..write('novelId: $novelId, ')
          ..write('position: $position, ')
          ..write('sourceChapterKey: $sourceChapterKey, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('status: $status, ')
          ..write('body: $body, ')
          ..write('charCount: $charCount, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('lastError: $lastError, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    novelId,
    position,
    sourceChapterKey,
    title,
    url,
    status,
    body,
    charCount,
    downloadedAt,
    lastError,
    attempts,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterRow &&
          other.id == this.id &&
          other.novelId == this.novelId &&
          other.position == this.position &&
          other.sourceChapterKey == this.sourceChapterKey &&
          other.title == this.title &&
          other.url == this.url &&
          other.status == this.status &&
          other.body == this.body &&
          other.charCount == this.charCount &&
          other.downloadedAt == this.downloadedAt &&
          other.lastError == this.lastError &&
          other.attempts == this.attempts);
}

class ChaptersCompanion extends UpdateCompanion<ChapterRow> {
  final Value<int> id;
  final Value<int> novelId;
  final Value<int> position;
  final Value<String> sourceChapterKey;
  final Value<String> title;
  final Value<String?> url;
  final Value<ChapterStatus> status;
  final Value<String?> body;
  final Value<int> charCount;
  final Value<DateTime?> downloadedAt;
  final Value<String?> lastError;
  final Value<int> attempts;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.novelId = const Value.absent(),
    this.position = const Value.absent(),
    this.sourceChapterKey = const Value.absent(),
    this.title = const Value.absent(),
    this.url = const Value.absent(),
    this.status = const Value.absent(),
    this.body = const Value.absent(),
    this.charCount = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.attempts = const Value.absent(),
  });
  ChaptersCompanion.insert({
    this.id = const Value.absent(),
    required int novelId,
    required int position,
    required String sourceChapterKey,
    required String title,
    this.url = const Value.absent(),
    this.status = const Value.absent(),
    this.body = const Value.absent(),
    this.charCount = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.attempts = const Value.absent(),
  }) : novelId = Value(novelId),
       position = Value(position),
       sourceChapterKey = Value(sourceChapterKey),
       title = Value(title);
  static Insertable<ChapterRow> custom({
    Expression<int>? id,
    Expression<int>? novelId,
    Expression<int>? position,
    Expression<String>? sourceChapterKey,
    Expression<String>? title,
    Expression<String>? url,
    Expression<int>? status,
    Expression<String>? body,
    Expression<int>? charCount,
    Expression<DateTime>? downloadedAt,
    Expression<String>? lastError,
    Expression<int>? attempts,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (novelId != null) 'novel_id': novelId,
      if (position != null) 'position': position,
      if (sourceChapterKey != null) 'source_chapter_key': sourceChapterKey,
      if (title != null) 'title': title,
      if (url != null) 'url': url,
      if (status != null) 'status': status,
      if (body != null) 'body': body,
      if (charCount != null) 'char_count': charCount,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (lastError != null) 'last_error': lastError,
      if (attempts != null) 'attempts': attempts,
    });
  }

  ChaptersCompanion copyWith({
    Value<int>? id,
    Value<int>? novelId,
    Value<int>? position,
    Value<String>? sourceChapterKey,
    Value<String>? title,
    Value<String?>? url,
    Value<ChapterStatus>? status,
    Value<String?>? body,
    Value<int>? charCount,
    Value<DateTime?>? downloadedAt,
    Value<String?>? lastError,
    Value<int>? attempts,
  }) {
    return ChaptersCompanion(
      id: id ?? this.id,
      novelId: novelId ?? this.novelId,
      position: position ?? this.position,
      sourceChapterKey: sourceChapterKey ?? this.sourceChapterKey,
      title: title ?? this.title,
      url: url ?? this.url,
      status: status ?? this.status,
      body: body ?? this.body,
      charCount: charCount ?? this.charCount,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      lastError: lastError ?? this.lastError,
      attempts: attempts ?? this.attempts,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (novelId.present) {
      map['novel_id'] = Variable<int>(novelId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (sourceChapterKey.present) {
      map['source_chapter_key'] = Variable<String>(sourceChapterKey.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(
        $ChaptersTable.$converterstatus.toSql(status.value),
      );
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (charCount.present) {
      map['char_count'] = Variable<int>(charCount.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('novelId: $novelId, ')
          ..write('position: $position, ')
          ..write('sourceChapterKey: $sourceChapterKey, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('status: $status, ')
          ..write('body: $body, ')
          ..write('charCount: $charCount, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('lastError: $lastError, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }
}

class $VolumesTable extends Volumes with TableInfo<$VolumesTable, VolumeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VolumesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _novelIdMeta = const VerificationMeta(
    'novelId',
  );
  @override
  late final GeneratedColumn<int> novelId = GeneratedColumn<int>(
    'novel_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES novels (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startPositionMeta = const VerificationMeta(
    'startPosition',
  );
  @override
  late final GeneratedColumn<int> startPosition = GeneratedColumn<int>(
    'start_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endPositionMeta = const VerificationMeta(
    'endPosition',
  );
  @override
  late final GeneratedColumn<int> endPosition = GeneratedColumn<int>(
    'end_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pdfPathMeta = const VerificationMeta(
    'pdfPath',
  );
  @override
  late final GeneratedColumn<String> pdfPath = GeneratedColumn<String>(
    'pdf_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _builtAtMeta = const VerificationMeta(
    'builtAt',
  );
  @override
  late final GeneratedColumn<DateTime> builtAt = GeneratedColumn<DateTime>(
    'built_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _staleMeta = const VerificationMeta('stale');
  @override
  late final GeneratedColumn<bool> stale = GeneratedColumn<bool>(
    'stale',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stale" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastReadPageMeta = const VerificationMeta(
    'lastReadPage',
  );
  @override
  late final GeneratedColumn<int> lastReadPage = GeneratedColumn<int>(
    'last_read_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    novelId,
    number,
    startPosition,
    endPosition,
    pdfPath,
    pageCount,
    byteSize,
    builtAt,
    stale,
    lastReadPage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'volumes';
  @override
  VerificationContext validateIntegrity(
    Insertable<VolumeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('novel_id')) {
      context.handle(
        _novelIdMeta,
        novelId.isAcceptableOrUnknown(data['novel_id']!, _novelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_novelIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('start_position')) {
      context.handle(
        _startPositionMeta,
        startPosition.isAcceptableOrUnknown(
          data['start_position']!,
          _startPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startPositionMeta);
    }
    if (data.containsKey('end_position')) {
      context.handle(
        _endPositionMeta,
        endPosition.isAcceptableOrUnknown(
          data['end_position']!,
          _endPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endPositionMeta);
    }
    if (data.containsKey('pdf_path')) {
      context.handle(
        _pdfPathMeta,
        pdfPath.isAcceptableOrUnknown(data['pdf_path']!, _pdfPathMeta),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    }
    if (data.containsKey('built_at')) {
      context.handle(
        _builtAtMeta,
        builtAt.isAcceptableOrUnknown(data['built_at']!, _builtAtMeta),
      );
    }
    if (data.containsKey('stale')) {
      context.handle(
        _staleMeta,
        stale.isAcceptableOrUnknown(data['stale']!, _staleMeta),
      );
    }
    if (data.containsKey('last_read_page')) {
      context.handle(
        _lastReadPageMeta,
        lastReadPage.isAcceptableOrUnknown(
          data['last_read_page']!,
          _lastReadPageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {novelId, number},
  ];
  @override
  VolumeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VolumeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      novelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}novel_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      startPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_position'],
      )!,
      endPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_position'],
      )!,
      pdfPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pdf_path'],
      ),
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      builtAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}built_at'],
      ),
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
      lastReadPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_read_page'],
      )!,
    );
  }

  @override
  $VolumesTable createAlias(String alias) {
    return $VolumesTable(attachedDatabase, alias);
  }
}

class VolumeRow extends DataClass implements Insertable<VolumeRow> {
  final int id;
  final int novelId;

  /// 1-based volume number.
  final int number;

  /// Inclusive chapter positions covered by this PDF.
  final int startPosition;
  final int endPosition;
  final String? pdfPath;
  final int pageCount;
  final int byteSize;
  final DateTime? builtAt;

  /// Set when the chapters underneath changed after the PDF was written, so
  /// the UI can offer a rebuild.
  final bool stale;

  /// Last page the reader was on, so reopening resumes in place.
  final int lastReadPage;
  const VolumeRow({
    required this.id,
    required this.novelId,
    required this.number,
    required this.startPosition,
    required this.endPosition,
    this.pdfPath,
    required this.pageCount,
    required this.byteSize,
    this.builtAt,
    required this.stale,
    required this.lastReadPage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['novel_id'] = Variable<int>(novelId);
    map['number'] = Variable<int>(number);
    map['start_position'] = Variable<int>(startPosition);
    map['end_position'] = Variable<int>(endPosition);
    if (!nullToAbsent || pdfPath != null) {
      map['pdf_path'] = Variable<String>(pdfPath);
    }
    map['page_count'] = Variable<int>(pageCount);
    map['byte_size'] = Variable<int>(byteSize);
    if (!nullToAbsent || builtAt != null) {
      map['built_at'] = Variable<DateTime>(builtAt);
    }
    map['stale'] = Variable<bool>(stale);
    map['last_read_page'] = Variable<int>(lastReadPage);
    return map;
  }

  VolumesCompanion toCompanion(bool nullToAbsent) {
    return VolumesCompanion(
      id: Value(id),
      novelId: Value(novelId),
      number: Value(number),
      startPosition: Value(startPosition),
      endPosition: Value(endPosition),
      pdfPath: pdfPath == null && nullToAbsent
          ? const Value.absent()
          : Value(pdfPath),
      pageCount: Value(pageCount),
      byteSize: Value(byteSize),
      builtAt: builtAt == null && nullToAbsent
          ? const Value.absent()
          : Value(builtAt),
      stale: Value(stale),
      lastReadPage: Value(lastReadPage),
    );
  }

  factory VolumeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VolumeRow(
      id: serializer.fromJson<int>(json['id']),
      novelId: serializer.fromJson<int>(json['novelId']),
      number: serializer.fromJson<int>(json['number']),
      startPosition: serializer.fromJson<int>(json['startPosition']),
      endPosition: serializer.fromJson<int>(json['endPosition']),
      pdfPath: serializer.fromJson<String?>(json['pdfPath']),
      pageCount: serializer.fromJson<int>(json['pageCount']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      builtAt: serializer.fromJson<DateTime?>(json['builtAt']),
      stale: serializer.fromJson<bool>(json['stale']),
      lastReadPage: serializer.fromJson<int>(json['lastReadPage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'novelId': serializer.toJson<int>(novelId),
      'number': serializer.toJson<int>(number),
      'startPosition': serializer.toJson<int>(startPosition),
      'endPosition': serializer.toJson<int>(endPosition),
      'pdfPath': serializer.toJson<String?>(pdfPath),
      'pageCount': serializer.toJson<int>(pageCount),
      'byteSize': serializer.toJson<int>(byteSize),
      'builtAt': serializer.toJson<DateTime?>(builtAt),
      'stale': serializer.toJson<bool>(stale),
      'lastReadPage': serializer.toJson<int>(lastReadPage),
    };
  }

  VolumeRow copyWith({
    int? id,
    int? novelId,
    int? number,
    int? startPosition,
    int? endPosition,
    Value<String?> pdfPath = const Value.absent(),
    int? pageCount,
    int? byteSize,
    Value<DateTime?> builtAt = const Value.absent(),
    bool? stale,
    int? lastReadPage,
  }) => VolumeRow(
    id: id ?? this.id,
    novelId: novelId ?? this.novelId,
    number: number ?? this.number,
    startPosition: startPosition ?? this.startPosition,
    endPosition: endPosition ?? this.endPosition,
    pdfPath: pdfPath.present ? pdfPath.value : this.pdfPath,
    pageCount: pageCount ?? this.pageCount,
    byteSize: byteSize ?? this.byteSize,
    builtAt: builtAt.present ? builtAt.value : this.builtAt,
    stale: stale ?? this.stale,
    lastReadPage: lastReadPage ?? this.lastReadPage,
  );
  VolumeRow copyWithCompanion(VolumesCompanion data) {
    return VolumeRow(
      id: data.id.present ? data.id.value : this.id,
      novelId: data.novelId.present ? data.novelId.value : this.novelId,
      number: data.number.present ? data.number.value : this.number,
      startPosition: data.startPosition.present
          ? data.startPosition.value
          : this.startPosition,
      endPosition: data.endPosition.present
          ? data.endPosition.value
          : this.endPosition,
      pdfPath: data.pdfPath.present ? data.pdfPath.value : this.pdfPath,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      builtAt: data.builtAt.present ? data.builtAt.value : this.builtAt,
      stale: data.stale.present ? data.stale.value : this.stale,
      lastReadPage: data.lastReadPage.present
          ? data.lastReadPage.value
          : this.lastReadPage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VolumeRow(')
          ..write('id: $id, ')
          ..write('novelId: $novelId, ')
          ..write('number: $number, ')
          ..write('startPosition: $startPosition, ')
          ..write('endPosition: $endPosition, ')
          ..write('pdfPath: $pdfPath, ')
          ..write('pageCount: $pageCount, ')
          ..write('byteSize: $byteSize, ')
          ..write('builtAt: $builtAt, ')
          ..write('stale: $stale, ')
          ..write('lastReadPage: $lastReadPage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    novelId,
    number,
    startPosition,
    endPosition,
    pdfPath,
    pageCount,
    byteSize,
    builtAt,
    stale,
    lastReadPage,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VolumeRow &&
          other.id == this.id &&
          other.novelId == this.novelId &&
          other.number == this.number &&
          other.startPosition == this.startPosition &&
          other.endPosition == this.endPosition &&
          other.pdfPath == this.pdfPath &&
          other.pageCount == this.pageCount &&
          other.byteSize == this.byteSize &&
          other.builtAt == this.builtAt &&
          other.stale == this.stale &&
          other.lastReadPage == this.lastReadPage);
}

class VolumesCompanion extends UpdateCompanion<VolumeRow> {
  final Value<int> id;
  final Value<int> novelId;
  final Value<int> number;
  final Value<int> startPosition;
  final Value<int> endPosition;
  final Value<String?> pdfPath;
  final Value<int> pageCount;
  final Value<int> byteSize;
  final Value<DateTime?> builtAt;
  final Value<bool> stale;
  final Value<int> lastReadPage;
  const VolumesCompanion({
    this.id = const Value.absent(),
    this.novelId = const Value.absent(),
    this.number = const Value.absent(),
    this.startPosition = const Value.absent(),
    this.endPosition = const Value.absent(),
    this.pdfPath = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.builtAt = const Value.absent(),
    this.stale = const Value.absent(),
    this.lastReadPage = const Value.absent(),
  });
  VolumesCompanion.insert({
    this.id = const Value.absent(),
    required int novelId,
    required int number,
    required int startPosition,
    required int endPosition,
    this.pdfPath = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.builtAt = const Value.absent(),
    this.stale = const Value.absent(),
    this.lastReadPage = const Value.absent(),
  }) : novelId = Value(novelId),
       number = Value(number),
       startPosition = Value(startPosition),
       endPosition = Value(endPosition);
  static Insertable<VolumeRow> custom({
    Expression<int>? id,
    Expression<int>? novelId,
    Expression<int>? number,
    Expression<int>? startPosition,
    Expression<int>? endPosition,
    Expression<String>? pdfPath,
    Expression<int>? pageCount,
    Expression<int>? byteSize,
    Expression<DateTime>? builtAt,
    Expression<bool>? stale,
    Expression<int>? lastReadPage,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (novelId != null) 'novel_id': novelId,
      if (number != null) 'number': number,
      if (startPosition != null) 'start_position': startPosition,
      if (endPosition != null) 'end_position': endPosition,
      if (pdfPath != null) 'pdf_path': pdfPath,
      if (pageCount != null) 'page_count': pageCount,
      if (byteSize != null) 'byte_size': byteSize,
      if (builtAt != null) 'built_at': builtAt,
      if (stale != null) 'stale': stale,
      if (lastReadPage != null) 'last_read_page': lastReadPage,
    });
  }

  VolumesCompanion copyWith({
    Value<int>? id,
    Value<int>? novelId,
    Value<int>? number,
    Value<int>? startPosition,
    Value<int>? endPosition,
    Value<String?>? pdfPath,
    Value<int>? pageCount,
    Value<int>? byteSize,
    Value<DateTime?>? builtAt,
    Value<bool>? stale,
    Value<int>? lastReadPage,
  }) {
    return VolumesCompanion(
      id: id ?? this.id,
      novelId: novelId ?? this.novelId,
      number: number ?? this.number,
      startPosition: startPosition ?? this.startPosition,
      endPosition: endPosition ?? this.endPosition,
      pdfPath: pdfPath ?? this.pdfPath,
      pageCount: pageCount ?? this.pageCount,
      byteSize: byteSize ?? this.byteSize,
      builtAt: builtAt ?? this.builtAt,
      stale: stale ?? this.stale,
      lastReadPage: lastReadPage ?? this.lastReadPage,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (novelId.present) {
      map['novel_id'] = Variable<int>(novelId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (startPosition.present) {
      map['start_position'] = Variable<int>(startPosition.value);
    }
    if (endPosition.present) {
      map['end_position'] = Variable<int>(endPosition.value);
    }
    if (pdfPath.present) {
      map['pdf_path'] = Variable<String>(pdfPath.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (builtAt.present) {
      map['built_at'] = Variable<DateTime>(builtAt.value);
    }
    if (stale.present) {
      map['stale'] = Variable<bool>(stale.value);
    }
    if (lastReadPage.present) {
      map['last_read_page'] = Variable<int>(lastReadPage.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VolumesCompanion(')
          ..write('id: $id, ')
          ..write('novelId: $novelId, ')
          ..write('number: $number, ')
          ..write('startPosition: $startPosition, ')
          ..write('endPosition: $endPosition, ')
          ..write('pdfPath: $pdfPath, ')
          ..write('pageCount: $pageCount, ')
          ..write('byteSize: $byteSize, ')
          ..write('builtAt: $builtAt, ')
          ..write('stale: $stale, ')
          ..write('lastReadPage: $lastReadPage')
          ..write(')'))
        .toString();
  }
}

class $JobsTable extends Jobs with TableInfo<$JobsTable, JobRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _novelIdMeta = const VerificationMeta(
    'novelId',
  );
  @override
  late final GeneratedColumn<int> novelId = GeneratedColumn<int>(
    'novel_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES novels (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<JobStatus, int> status =
      GeneratedColumn<int>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(JobStatus.queued.index),
      ).withConverter<JobStatus>($JobsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<JobBlocker, int> blocker =
      GeneratedColumn<int>(
        'blocker',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(JobBlocker.none.index),
      ).withConverter<JobBlocker>($JobsTable.$converterblocker);
  static const VerificationMeta _startPositionMeta = const VerificationMeta(
    'startPosition',
  );
  @override
  late final GeneratedColumn<int> startPosition = GeneratedColumn<int>(
    'start_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endPositionMeta = const VerificationMeta(
    'endPosition',
  );
  @override
  late final GeneratedColumn<int> endPosition = GeneratedColumn<int>(
    'end_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<int> cursor = GeneratedColumn<int>(
    'cursor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _delayMsMeta = const VerificationMeta(
    'delayMs',
  );
  @override
  late final GeneratedColumn<int> delayMs = GeneratedColumn<int>(
    'delay_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3000),
  );
  static const VerificationMeta _autoBuildPdfMeta = const VerificationMeta(
    'autoBuildPdf',
  );
  @override
  late final GeneratedColumn<bool> autoBuildPdf = GeneratedColumn<bool>(
    'auto_build_pdf',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_build_pdf" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _doneCountMeta = const VerificationMeta(
    'doneCount',
  );
  @override
  late final GeneratedColumn<int> doneCount = GeneratedColumn<int>(
    'done_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _failedCountMeta = const VerificationMeta(
    'failedCount',
  );
  @override
  late final GeneratedColumn<int> failedCount = GeneratedColumn<int>(
    'failed_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _skippedCountMeta = const VerificationMeta(
    'skippedCount',
  );
  @override
  late final GeneratedColumn<int> skippedCount = GeneratedColumn<int>(
    'skipped_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _blockerUrlMeta = const VerificationMeta(
    'blockerUrl',
  );
  @override
  late final GeneratedColumn<String> blockerUrl = GeneratedColumn<String>(
    'blocker_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    novelId,
    status,
    blocker,
    startPosition,
    endPosition,
    cursor,
    delayMs,
    autoBuildPdf,
    doneCount,
    failedCount,
    skippedCount,
    lastError,
    blockerUrl,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<JobRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('novel_id')) {
      context.handle(
        _novelIdMeta,
        novelId.isAcceptableOrUnknown(data['novel_id']!, _novelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_novelIdMeta);
    }
    if (data.containsKey('start_position')) {
      context.handle(
        _startPositionMeta,
        startPosition.isAcceptableOrUnknown(
          data['start_position']!,
          _startPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startPositionMeta);
    }
    if (data.containsKey('end_position')) {
      context.handle(
        _endPositionMeta,
        endPosition.isAcceptableOrUnknown(
          data['end_position']!,
          _endPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endPositionMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    } else if (isInserting) {
      context.missing(_cursorMeta);
    }
    if (data.containsKey('delay_ms')) {
      context.handle(
        _delayMsMeta,
        delayMs.isAcceptableOrUnknown(data['delay_ms']!, _delayMsMeta),
      );
    }
    if (data.containsKey('auto_build_pdf')) {
      context.handle(
        _autoBuildPdfMeta,
        autoBuildPdf.isAcceptableOrUnknown(
          data['auto_build_pdf']!,
          _autoBuildPdfMeta,
        ),
      );
    }
    if (data.containsKey('done_count')) {
      context.handle(
        _doneCountMeta,
        doneCount.isAcceptableOrUnknown(data['done_count']!, _doneCountMeta),
      );
    }
    if (data.containsKey('failed_count')) {
      context.handle(
        _failedCountMeta,
        failedCount.isAcceptableOrUnknown(
          data['failed_count']!,
          _failedCountMeta,
        ),
      );
    }
    if (data.containsKey('skipped_count')) {
      context.handle(
        _skippedCountMeta,
        skippedCount.isAcceptableOrUnknown(
          data['skipped_count']!,
          _skippedCountMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('blocker_url')) {
      context.handle(
        _blockerUrlMeta,
        blockerUrl.isAcceptableOrUnknown(data['blocker_url']!, _blockerUrlMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JobRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      novelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}novel_id'],
      )!,
      status: $JobsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}status'],
        )!,
      ),
      blocker: $JobsTable.$converterblocker.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}blocker'],
        )!,
      ),
      startPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_position'],
      )!,
      endPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_position'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor'],
      )!,
      delayMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delay_ms'],
      )!,
      autoBuildPdf: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_build_pdf'],
      )!,
      doneCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}done_count'],
      )!,
      failedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failed_count'],
      )!,
      skippedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skipped_count'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      blockerUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blocker_url'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $JobsTable createAlias(String alias) {
    return $JobsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<JobStatus, int, int> $converterstatus =
      const EnumIndexConverter<JobStatus>(JobStatus.values);
  static JsonTypeConverter2<JobBlocker, int, int> $converterblocker =
      const EnumIndexConverter<JobBlocker>(JobBlocker.values);
}

class JobRow extends DataClass implements Insertable<JobRow> {
  final int id;
  final int novelId;
  final JobStatus status;
  final JobBlocker blocker;

  /// Inclusive chapter positions this job covers.
  final int startPosition;
  final int endPosition;

  /// Next position to attempt. Checkpointed after every chapter so an Android
  /// foreground-service kill costs at most one chapter of progress.
  final int cursor;

  /// Idle gap between one chapter finishing and the next request, in ms.
  final int delayMs;

  /// Build the volume PDFs as the job completes each one.
  final bool autoBuildPdf;
  final int doneCount;
  final int failedCount;
  final int skippedCount;
  final String? lastError;

  /// Where the user should be sent to unblock the job (login or challenge).
  final String? blockerUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  const JobRow({
    required this.id,
    required this.novelId,
    required this.status,
    required this.blocker,
    required this.startPosition,
    required this.endPosition,
    required this.cursor,
    required this.delayMs,
    required this.autoBuildPdf,
    required this.doneCount,
    required this.failedCount,
    required this.skippedCount,
    this.lastError,
    this.blockerUrl,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['novel_id'] = Variable<int>(novelId);
    {
      map['status'] = Variable<int>($JobsTable.$converterstatus.toSql(status));
    }
    {
      map['blocker'] = Variable<int>(
        $JobsTable.$converterblocker.toSql(blocker),
      );
    }
    map['start_position'] = Variable<int>(startPosition);
    map['end_position'] = Variable<int>(endPosition);
    map['cursor'] = Variable<int>(cursor);
    map['delay_ms'] = Variable<int>(delayMs);
    map['auto_build_pdf'] = Variable<bool>(autoBuildPdf);
    map['done_count'] = Variable<int>(doneCount);
    map['failed_count'] = Variable<int>(failedCount);
    map['skipped_count'] = Variable<int>(skippedCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || blockerUrl != null) {
      map['blocker_url'] = Variable<String>(blockerUrl);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  JobsCompanion toCompanion(bool nullToAbsent) {
    return JobsCompanion(
      id: Value(id),
      novelId: Value(novelId),
      status: Value(status),
      blocker: Value(blocker),
      startPosition: Value(startPosition),
      endPosition: Value(endPosition),
      cursor: Value(cursor),
      delayMs: Value(delayMs),
      autoBuildPdf: Value(autoBuildPdf),
      doneCount: Value(doneCount),
      failedCount: Value(failedCount),
      skippedCount: Value(skippedCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      blockerUrl: blockerUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(blockerUrl),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory JobRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JobRow(
      id: serializer.fromJson<int>(json['id']),
      novelId: serializer.fromJson<int>(json['novelId']),
      status: $JobsTable.$converterstatus.fromJson(
        serializer.fromJson<int>(json['status']),
      ),
      blocker: $JobsTable.$converterblocker.fromJson(
        serializer.fromJson<int>(json['blocker']),
      ),
      startPosition: serializer.fromJson<int>(json['startPosition']),
      endPosition: serializer.fromJson<int>(json['endPosition']),
      cursor: serializer.fromJson<int>(json['cursor']),
      delayMs: serializer.fromJson<int>(json['delayMs']),
      autoBuildPdf: serializer.fromJson<bool>(json['autoBuildPdf']),
      doneCount: serializer.fromJson<int>(json['doneCount']),
      failedCount: serializer.fromJson<int>(json['failedCount']),
      skippedCount: serializer.fromJson<int>(json['skippedCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      blockerUrl: serializer.fromJson<String?>(json['blockerUrl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'novelId': serializer.toJson<int>(novelId),
      'status': serializer.toJson<int>(
        $JobsTable.$converterstatus.toJson(status),
      ),
      'blocker': serializer.toJson<int>(
        $JobsTable.$converterblocker.toJson(blocker),
      ),
      'startPosition': serializer.toJson<int>(startPosition),
      'endPosition': serializer.toJson<int>(endPosition),
      'cursor': serializer.toJson<int>(cursor),
      'delayMs': serializer.toJson<int>(delayMs),
      'autoBuildPdf': serializer.toJson<bool>(autoBuildPdf),
      'doneCount': serializer.toJson<int>(doneCount),
      'failedCount': serializer.toJson<int>(failedCount),
      'skippedCount': serializer.toJson<int>(skippedCount),
      'lastError': serializer.toJson<String?>(lastError),
      'blockerUrl': serializer.toJson<String?>(blockerUrl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  JobRow copyWith({
    int? id,
    int? novelId,
    JobStatus? status,
    JobBlocker? blocker,
    int? startPosition,
    int? endPosition,
    int? cursor,
    int? delayMs,
    bool? autoBuildPdf,
    int? doneCount,
    int? failedCount,
    int? skippedCount,
    Value<String?> lastError = const Value.absent(),
    Value<String?> blockerUrl = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => JobRow(
    id: id ?? this.id,
    novelId: novelId ?? this.novelId,
    status: status ?? this.status,
    blocker: blocker ?? this.blocker,
    startPosition: startPosition ?? this.startPosition,
    endPosition: endPosition ?? this.endPosition,
    cursor: cursor ?? this.cursor,
    delayMs: delayMs ?? this.delayMs,
    autoBuildPdf: autoBuildPdf ?? this.autoBuildPdf,
    doneCount: doneCount ?? this.doneCount,
    failedCount: failedCount ?? this.failedCount,
    skippedCount: skippedCount ?? this.skippedCount,
    lastError: lastError.present ? lastError.value : this.lastError,
    blockerUrl: blockerUrl.present ? blockerUrl.value : this.blockerUrl,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  JobRow copyWithCompanion(JobsCompanion data) {
    return JobRow(
      id: data.id.present ? data.id.value : this.id,
      novelId: data.novelId.present ? data.novelId.value : this.novelId,
      status: data.status.present ? data.status.value : this.status,
      blocker: data.blocker.present ? data.blocker.value : this.blocker,
      startPosition: data.startPosition.present
          ? data.startPosition.value
          : this.startPosition,
      endPosition: data.endPosition.present
          ? data.endPosition.value
          : this.endPosition,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      delayMs: data.delayMs.present ? data.delayMs.value : this.delayMs,
      autoBuildPdf: data.autoBuildPdf.present
          ? data.autoBuildPdf.value
          : this.autoBuildPdf,
      doneCount: data.doneCount.present ? data.doneCount.value : this.doneCount,
      failedCount: data.failedCount.present
          ? data.failedCount.value
          : this.failedCount,
      skippedCount: data.skippedCount.present
          ? data.skippedCount.value
          : this.skippedCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      blockerUrl: data.blockerUrl.present
          ? data.blockerUrl.value
          : this.blockerUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JobRow(')
          ..write('id: $id, ')
          ..write('novelId: $novelId, ')
          ..write('status: $status, ')
          ..write('blocker: $blocker, ')
          ..write('startPosition: $startPosition, ')
          ..write('endPosition: $endPosition, ')
          ..write('cursor: $cursor, ')
          ..write('delayMs: $delayMs, ')
          ..write('autoBuildPdf: $autoBuildPdf, ')
          ..write('doneCount: $doneCount, ')
          ..write('failedCount: $failedCount, ')
          ..write('skippedCount: $skippedCount, ')
          ..write('lastError: $lastError, ')
          ..write('blockerUrl: $blockerUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    novelId,
    status,
    blocker,
    startPosition,
    endPosition,
    cursor,
    delayMs,
    autoBuildPdf,
    doneCount,
    failedCount,
    skippedCount,
    lastError,
    blockerUrl,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JobRow &&
          other.id == this.id &&
          other.novelId == this.novelId &&
          other.status == this.status &&
          other.blocker == this.blocker &&
          other.startPosition == this.startPosition &&
          other.endPosition == this.endPosition &&
          other.cursor == this.cursor &&
          other.delayMs == this.delayMs &&
          other.autoBuildPdf == this.autoBuildPdf &&
          other.doneCount == this.doneCount &&
          other.failedCount == this.failedCount &&
          other.skippedCount == this.skippedCount &&
          other.lastError == this.lastError &&
          other.blockerUrl == this.blockerUrl &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class JobsCompanion extends UpdateCompanion<JobRow> {
  final Value<int> id;
  final Value<int> novelId;
  final Value<JobStatus> status;
  final Value<JobBlocker> blocker;
  final Value<int> startPosition;
  final Value<int> endPosition;
  final Value<int> cursor;
  final Value<int> delayMs;
  final Value<bool> autoBuildPdf;
  final Value<int> doneCount;
  final Value<int> failedCount;
  final Value<int> skippedCount;
  final Value<String?> lastError;
  final Value<String?> blockerUrl;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const JobsCompanion({
    this.id = const Value.absent(),
    this.novelId = const Value.absent(),
    this.status = const Value.absent(),
    this.blocker = const Value.absent(),
    this.startPosition = const Value.absent(),
    this.endPosition = const Value.absent(),
    this.cursor = const Value.absent(),
    this.delayMs = const Value.absent(),
    this.autoBuildPdf = const Value.absent(),
    this.doneCount = const Value.absent(),
    this.failedCount = const Value.absent(),
    this.skippedCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.blockerUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  JobsCompanion.insert({
    this.id = const Value.absent(),
    required int novelId,
    this.status = const Value.absent(),
    this.blocker = const Value.absent(),
    required int startPosition,
    required int endPosition,
    required int cursor,
    this.delayMs = const Value.absent(),
    this.autoBuildPdf = const Value.absent(),
    this.doneCount = const Value.absent(),
    this.failedCount = const Value.absent(),
    this.skippedCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.blockerUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : novelId = Value(novelId),
       startPosition = Value(startPosition),
       endPosition = Value(endPosition),
       cursor = Value(cursor);
  static Insertable<JobRow> custom({
    Expression<int>? id,
    Expression<int>? novelId,
    Expression<int>? status,
    Expression<int>? blocker,
    Expression<int>? startPosition,
    Expression<int>? endPosition,
    Expression<int>? cursor,
    Expression<int>? delayMs,
    Expression<bool>? autoBuildPdf,
    Expression<int>? doneCount,
    Expression<int>? failedCount,
    Expression<int>? skippedCount,
    Expression<String>? lastError,
    Expression<String>? blockerUrl,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (novelId != null) 'novel_id': novelId,
      if (status != null) 'status': status,
      if (blocker != null) 'blocker': blocker,
      if (startPosition != null) 'start_position': startPosition,
      if (endPosition != null) 'end_position': endPosition,
      if (cursor != null) 'cursor': cursor,
      if (delayMs != null) 'delay_ms': delayMs,
      if (autoBuildPdf != null) 'auto_build_pdf': autoBuildPdf,
      if (doneCount != null) 'done_count': doneCount,
      if (failedCount != null) 'failed_count': failedCount,
      if (skippedCount != null) 'skipped_count': skippedCount,
      if (lastError != null) 'last_error': lastError,
      if (blockerUrl != null) 'blocker_url': blockerUrl,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  JobsCompanion copyWith({
    Value<int>? id,
    Value<int>? novelId,
    Value<JobStatus>? status,
    Value<JobBlocker>? blocker,
    Value<int>? startPosition,
    Value<int>? endPosition,
    Value<int>? cursor,
    Value<int>? delayMs,
    Value<bool>? autoBuildPdf,
    Value<int>? doneCount,
    Value<int>? failedCount,
    Value<int>? skippedCount,
    Value<String?>? lastError,
    Value<String?>? blockerUrl,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return JobsCompanion(
      id: id ?? this.id,
      novelId: novelId ?? this.novelId,
      status: status ?? this.status,
      blocker: blocker ?? this.blocker,
      startPosition: startPosition ?? this.startPosition,
      endPosition: endPosition ?? this.endPosition,
      cursor: cursor ?? this.cursor,
      delayMs: delayMs ?? this.delayMs,
      autoBuildPdf: autoBuildPdf ?? this.autoBuildPdf,
      doneCount: doneCount ?? this.doneCount,
      failedCount: failedCount ?? this.failedCount,
      skippedCount: skippedCount ?? this.skippedCount,
      lastError: lastError ?? this.lastError,
      blockerUrl: blockerUrl ?? this.blockerUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (novelId.present) {
      map['novel_id'] = Variable<int>(novelId.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(
        $JobsTable.$converterstatus.toSql(status.value),
      );
    }
    if (blocker.present) {
      map['blocker'] = Variable<int>(
        $JobsTable.$converterblocker.toSql(blocker.value),
      );
    }
    if (startPosition.present) {
      map['start_position'] = Variable<int>(startPosition.value);
    }
    if (endPosition.present) {
      map['end_position'] = Variable<int>(endPosition.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<int>(cursor.value);
    }
    if (delayMs.present) {
      map['delay_ms'] = Variable<int>(delayMs.value);
    }
    if (autoBuildPdf.present) {
      map['auto_build_pdf'] = Variable<bool>(autoBuildPdf.value);
    }
    if (doneCount.present) {
      map['done_count'] = Variable<int>(doneCount.value);
    }
    if (failedCount.present) {
      map['failed_count'] = Variable<int>(failedCount.value);
    }
    if (skippedCount.present) {
      map['skipped_count'] = Variable<int>(skippedCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (blockerUrl.present) {
      map['blocker_url'] = Variable<String>(blockerUrl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobsCompanion(')
          ..write('id: $id, ')
          ..write('novelId: $novelId, ')
          ..write('status: $status, ')
          ..write('blocker: $blocker, ')
          ..write('startPosition: $startPosition, ')
          ..write('endPosition: $endPosition, ')
          ..write('cursor: $cursor, ')
          ..write('delayMs: $delayMs, ')
          ..write('autoBuildPdf: $autoBuildPdf, ')
          ..write('doneCount: $doneCount, ')
          ..write('failedCount: $failedCount, ')
          ..write('skippedCount: $skippedCount, ')
          ..write('lastError: $lastError, ')
          ..write('blockerUrl: $blockerUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts
    with TableInfo<$AccountsTable, AccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccountStatus, int> status =
      GeneratedColumn<int>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: Constant(AccountStatus.loggedOut.index),
      ).withConverter<AccountStatus>($AccountsTable.$converterstatus);
  static const VerificationMeta _hasStoredPasswordMeta = const VerificationMeta(
    'hasStoredPassword',
  );
  @override
  late final GeneratedColumn<bool> hasStoredPassword = GeneratedColumn<bool>(
    'has_stored_password',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_stored_password" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastVerifiedAtMeta = const VerificationMeta(
    'lastVerifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastVerifiedAt =
      GeneratedColumn<DateTime>(
        'last_verified_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    username,
    displayName,
    status,
    hasStoredPassword,
    lastVerifiedAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('has_stored_password')) {
      context.handle(
        _hasStoredPasswordMeta,
        hasStoredPassword.isAcceptableOrUnknown(
          data['has_stored_password']!,
          _hasStoredPasswordMeta,
        ),
      );
    }
    if (data.containsKey('last_verified_at')) {
      context.handle(
        _lastVerifiedAtMeta,
        lastVerifiedAt.isAcceptableOrUnknown(
          data['last_verified_at']!,
          _lastVerifiedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId},
  ];
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      status: $AccountsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}status'],
        )!,
      ),
      hasStoredPassword: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_stored_password'],
      )!,
      lastVerifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_verified_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccountStatus, int, int> $converterstatus =
      const EnumIndexConverter<AccountStatus>(AccountStatus.values);
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final int id;
  final String sourceId;
  final String username;

  /// Display name the site reported after a successful login.
  final String? displayName;
  final AccountStatus status;

  /// Whether a password is held in the OS keychain for silent re-login.
  final bool hasStoredPassword;
  final DateTime? lastVerifiedAt;
  final String? lastError;
  const AccountRow({
    required this.id,
    required this.sourceId,
    required this.username,
    this.displayName,
    required this.status,
    required this.hasStoredPassword,
    this.lastVerifiedAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<String>(sourceId);
    map['username'] = Variable<String>(username);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    {
      map['status'] = Variable<int>(
        $AccountsTable.$converterstatus.toSql(status),
      );
    }
    map['has_stored_password'] = Variable<bool>(hasStoredPassword);
    if (!nullToAbsent || lastVerifiedAt != null) {
      map['last_verified_at'] = Variable<DateTime>(lastVerifiedAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      username: Value(username),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      status: Value(status),
      hasStoredPassword: Value(hasStoredPassword),
      lastVerifiedAt: lastVerifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastVerifiedAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory AccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      username: serializer.fromJson<String>(json['username']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      status: $AccountsTable.$converterstatus.fromJson(
        serializer.fromJson<int>(json['status']),
      ),
      hasStoredPassword: serializer.fromJson<bool>(json['hasStoredPassword']),
      lastVerifiedAt: serializer.fromJson<DateTime?>(json['lastVerifiedAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<String>(sourceId),
      'username': serializer.toJson<String>(username),
      'displayName': serializer.toJson<String?>(displayName),
      'status': serializer.toJson<int>(
        $AccountsTable.$converterstatus.toJson(status),
      ),
      'hasStoredPassword': serializer.toJson<bool>(hasStoredPassword),
      'lastVerifiedAt': serializer.toJson<DateTime?>(lastVerifiedAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  AccountRow copyWith({
    int? id,
    String? sourceId,
    String? username,
    Value<String?> displayName = const Value.absent(),
    AccountStatus? status,
    bool? hasStoredPassword,
    Value<DateTime?> lastVerifiedAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => AccountRow(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    username: username ?? this.username,
    displayName: displayName.present ? displayName.value : this.displayName,
    status: status ?? this.status,
    hasStoredPassword: hasStoredPassword ?? this.hasStoredPassword,
    lastVerifiedAt: lastVerifiedAt.present
        ? lastVerifiedAt.value
        : this.lastVerifiedAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  AccountRow copyWithCompanion(AccountsCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      username: data.username.present ? data.username.value : this.username,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      status: data.status.present ? data.status.value : this.status,
      hasStoredPassword: data.hasStoredPassword.present
          ? data.hasStoredPassword.value
          : this.hasStoredPassword,
      lastVerifiedAt: data.lastVerifiedAt.present
          ? data.lastVerifiedAt.value
          : this.lastVerifiedAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('status: $status, ')
          ..write('hasStoredPassword: $hasStoredPassword, ')
          ..write('lastVerifiedAt: $lastVerifiedAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    username,
    displayName,
    status,
    hasStoredPassword,
    lastVerifiedAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.username == this.username &&
          other.displayName == this.displayName &&
          other.status == this.status &&
          other.hasStoredPassword == this.hasStoredPassword &&
          other.lastVerifiedAt == this.lastVerifiedAt &&
          other.lastError == this.lastError);
}

class AccountsCompanion extends UpdateCompanion<AccountRow> {
  final Value<int> id;
  final Value<String> sourceId;
  final Value<String> username;
  final Value<String?> displayName;
  final Value<AccountStatus> status;
  final Value<bool> hasStoredPassword;
  final Value<DateTime?> lastVerifiedAt;
  final Value<String?> lastError;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.username = const Value.absent(),
    this.displayName = const Value.absent(),
    this.status = const Value.absent(),
    this.hasStoredPassword = const Value.absent(),
    this.lastVerifiedAt = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required String sourceId,
    this.username = const Value.absent(),
    this.displayName = const Value.absent(),
    this.status = const Value.absent(),
    this.hasStoredPassword = const Value.absent(),
    this.lastVerifiedAt = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : sourceId = Value(sourceId);
  static Insertable<AccountRow> custom({
    Expression<int>? id,
    Expression<String>? sourceId,
    Expression<String>? username,
    Expression<String>? displayName,
    Expression<int>? status,
    Expression<bool>? hasStoredPassword,
    Expression<DateTime>? lastVerifiedAt,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (username != null) 'username': username,
      if (displayName != null) 'display_name': displayName,
      if (status != null) 'status': status,
      if (hasStoredPassword != null) 'has_stored_password': hasStoredPassword,
      if (lastVerifiedAt != null) 'last_verified_at': lastVerifiedAt,
      if (lastError != null) 'last_error': lastError,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceId,
    Value<String>? username,
    Value<String?>? displayName,
    Value<AccountStatus>? status,
    Value<bool>? hasStoredPassword,
    Value<DateTime?>? lastVerifiedAt,
    Value<String?>? lastError,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      status: status ?? this.status,
      hasStoredPassword: hasStoredPassword ?? this.hasStoredPassword,
      lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(
        $AccountsTable.$converterstatus.toSql(status.value),
      );
    }
    if (hasStoredPassword.present) {
      map['has_stored_password'] = Variable<bool>(hasStoredPassword.value);
    }
    if (lastVerifiedAt.present) {
      map['last_verified_at'] = Variable<DateTime>(lastVerifiedAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('status: $status, ')
          ..write('hasStoredPassword: $hasStoredPassword, ')
          ..write('lastVerifiedAt: $lastVerifiedAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $NovelsTable novels = $NovelsTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $VolumesTable volumes = $VolumesTable(this);
  late final $JobsTable jobs = $JobsTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    novels,
    chapters,
    volumes,
    jobs,
    accounts,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'novels',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chapters', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'novels',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('volumes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'novels',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('jobs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$NovelsTableCreateCompanionBuilder =
    NovelsCompanion Function({
      Value<int> id,
      required String sourceId,
      required String sourceKey,
      required String title,
      Value<String> author,
      Value<String> description,
      Value<String?> coverUrl,
      required String url,
      Value<String> folderName,
      Value<int> advertisedChapters,
      Value<int> chaptersPerVolume,
      Value<DateTime> addedAt,
      Value<DateTime?> lastSyncedAt,
    });
typedef $$NovelsTableUpdateCompanionBuilder =
    NovelsCompanion Function({
      Value<int> id,
      Value<String> sourceId,
      Value<String> sourceKey,
      Value<String> title,
      Value<String> author,
      Value<String> description,
      Value<String?> coverUrl,
      Value<String> url,
      Value<String> folderName,
      Value<int> advertisedChapters,
      Value<int> chaptersPerVolume,
      Value<DateTime> addedAt,
      Value<DateTime?> lastSyncedAt,
    });

final class $$NovelsTableReferences
    extends BaseReferences<_$AppDatabase, $NovelsTable, NovelRow> {
  $$NovelsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChaptersTable, List<ChapterRow>>
  _chaptersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chapters,
    aliasName: 'novels__id__chapters__novel_id',
  );

  $$ChaptersTableProcessedTableManager get chaptersRefs {
    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.novelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_chaptersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VolumesTable, List<VolumeRow>> _volumesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.volumes,
    aliasName: 'novels__id__volumes__novel_id',
  );

  $$VolumesTableProcessedTableManager get volumesRefs {
    final manager = $$VolumesTableTableManager(
      $_db,
      $_db.volumes,
    ).filter((f) => f.novelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_volumesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$JobsTable, List<JobRow>> _jobsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.jobs,
    aliasName: 'novels__id__jobs__novel_id',
  );

  $$JobsTableProcessedTableManager get jobsRefs {
    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.novelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_jobsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NovelsTableFilterComposer
    extends Composer<_$AppDatabase, $NovelsTable> {
  $$NovelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get advertisedChapters => $composableBuilder(
    column: $table.advertisedChapters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chaptersPerVolume => $composableBuilder(
    column: $table.chaptersPerVolume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> chaptersRefs(
    Expression<bool> Function($$ChaptersTableFilterComposer f) f,
  ) {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.novelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> volumesRefs(
    Expression<bool> Function($$VolumesTableFilterComposer f) f,
  ) {
    final $$VolumesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.volumes,
      getReferencedColumn: (t) => t.novelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VolumesTableFilterComposer(
            $db: $db,
            $table: $db.volumes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> jobsRefs(
    Expression<bool> Function($$JobsTableFilterComposer f) f,
  ) {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.novelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NovelsTableOrderingComposer
    extends Composer<_$AppDatabase, $NovelsTable> {
  $$NovelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get advertisedChapters => $composableBuilder(
    column: $table.advertisedChapters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chaptersPerVolume => $composableBuilder(
    column: $table.chaptersPerVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NovelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NovelsTable> {
  $$NovelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get sourceKey =>
      $composableBuilder(column: $table.sourceKey, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get advertisedChapters => $composableBuilder(
    column: $table.advertisedChapters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chaptersPerVolume => $composableBuilder(
    column: $table.chaptersPerVolume,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  Expression<T> chaptersRefs<T extends Object>(
    Expression<T> Function($$ChaptersTableAnnotationComposer a) f,
  ) {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.novelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> volumesRefs<T extends Object>(
    Expression<T> Function($$VolumesTableAnnotationComposer a) f,
  ) {
    final $$VolumesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.volumes,
      getReferencedColumn: (t) => t.novelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VolumesTableAnnotationComposer(
            $db: $db,
            $table: $db.volumes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> jobsRefs<T extends Object>(
    Expression<T> Function($$JobsTableAnnotationComposer a) f,
  ) {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.novelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NovelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NovelsTable,
          NovelRow,
          $$NovelsTableFilterComposer,
          $$NovelsTableOrderingComposer,
          $$NovelsTableAnnotationComposer,
          $$NovelsTableCreateCompanionBuilder,
          $$NovelsTableUpdateCompanionBuilder,
          (NovelRow, $$NovelsTableReferences),
          NovelRow,
          PrefetchHooks Function({
            bool chaptersRefs,
            bool volumesRefs,
            bool jobsRefs,
          })
        > {
  $$NovelsTableTableManager(_$AppDatabase db, $NovelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NovelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NovelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NovelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> sourceKey = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> folderName = const Value.absent(),
                Value<int> advertisedChapters = const Value.absent(),
                Value<int> chaptersPerVolume = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
              }) => NovelsCompanion(
                id: id,
                sourceId: sourceId,
                sourceKey: sourceKey,
                title: title,
                author: author,
                description: description,
                coverUrl: coverUrl,
                url: url,
                folderName: folderName,
                advertisedChapters: advertisedChapters,
                chaptersPerVolume: chaptersPerVolume,
                addedAt: addedAt,
                lastSyncedAt: lastSyncedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceId,
                required String sourceKey,
                required String title,
                Value<String> author = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                required String url,
                Value<String> folderName = const Value.absent(),
                Value<int> advertisedChapters = const Value.absent(),
                Value<int> chaptersPerVolume = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
              }) => NovelsCompanion.insert(
                id: id,
                sourceId: sourceId,
                sourceKey: sourceKey,
                title: title,
                author: author,
                description: description,
                coverUrl: coverUrl,
                url: url,
                folderName: folderName,
                advertisedChapters: advertisedChapters,
                chaptersPerVolume: chaptersPerVolume,
                addedAt: addedAt,
                lastSyncedAt: lastSyncedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NovelsTable, NovelRow>(table),
                  $$NovelsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({chaptersRefs = false, volumesRefs = false, jobsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chaptersRefs) db.chapters,
                    if (volumesRefs) db.volumes,
                    if (jobsRefs) db.jobs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chaptersRefs)
                        await $_getPrefetchedData<
                          NovelRow,
                          $NovelsTable,
                          ChapterRow
                        >(
                          currentTable: table,
                          referencedTable: $$NovelsTableReferences
                              ._chaptersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NovelsTableReferences(
                                db,
                                table,
                                p0,
                              ).chaptersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.novelId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (volumesRefs)
                        await $_getPrefetchedData<
                          NovelRow,
                          $NovelsTable,
                          VolumeRow
                        >(
                          currentTable: table,
                          referencedTable: $$NovelsTableReferences
                              ._volumesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NovelsTableReferences(
                                db,
                                table,
                                p0,
                              ).volumesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.novelId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (jobsRefs)
                        await $_getPrefetchedData<
                          NovelRow,
                          $NovelsTable,
                          JobRow
                        >(
                          currentTable: table,
                          referencedTable: $$NovelsTableReferences
                              ._jobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NovelsTableReferences(db, table, p0).jobsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.novelId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$NovelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NovelsTable,
      NovelRow,
      $$NovelsTableFilterComposer,
      $$NovelsTableOrderingComposer,
      $$NovelsTableAnnotationComposer,
      $$NovelsTableCreateCompanionBuilder,
      $$NovelsTableUpdateCompanionBuilder,
      (NovelRow, $$NovelsTableReferences),
      NovelRow,
      PrefetchHooks Function({
        bool chaptersRefs,
        bool volumesRefs,
        bool jobsRefs,
      })
    >;
typedef $$ChaptersTableCreateCompanionBuilder =
    ChaptersCompanion Function({
      Value<int> id,
      required int novelId,
      required int position,
      required String sourceChapterKey,
      required String title,
      Value<String?> url,
      Value<ChapterStatus> status,
      Value<String?> body,
      Value<int> charCount,
      Value<DateTime?> downloadedAt,
      Value<String?> lastError,
      Value<int> attempts,
    });
typedef $$ChaptersTableUpdateCompanionBuilder =
    ChaptersCompanion Function({
      Value<int> id,
      Value<int> novelId,
      Value<int> position,
      Value<String> sourceChapterKey,
      Value<String> title,
      Value<String?> url,
      Value<ChapterStatus> status,
      Value<String?> body,
      Value<int> charCount,
      Value<DateTime?> downloadedAt,
      Value<String?> lastError,
      Value<int> attempts,
    });

final class $$ChaptersTableReferences
    extends BaseReferences<_$AppDatabase, $ChaptersTable, ChapterRow> {
  $$ChaptersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NovelsTable _novelIdTable(_$AppDatabase db) =>
      db.novels.createAlias('chapters__novel_id__novels__id');

  $$NovelsTableProcessedTableManager get novelId {
    final $_column = $_itemColumn<int>('novel_id')!;

    final manager = $$NovelsTableTableManager(
      $_db,
      $_db.novels,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_novelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceChapterKey => $composableBuilder(
    column: $table.sourceChapterKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ChapterStatus, ChapterStatus, int>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get charCount => $composableBuilder(
    column: $table.charCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  $$NovelsTableFilterComposer get novelId {
    final $$NovelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.novelId,
      referencedTable: $db.novels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NovelsTableFilterComposer(
            $db: $db,
            $table: $db.novels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceChapterKey => $composableBuilder(
    column: $table.sourceChapterKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get charCount => $composableBuilder(
    column: $table.charCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  $$NovelsTableOrderingComposer get novelId {
    final $$NovelsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.novelId,
      referencedTable: $db.novels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NovelsTableOrderingComposer(
            $db: $db,
            $table: $db.novels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get sourceChapterKey => $composableBuilder(
    column: $table.sourceChapterKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ChapterStatus, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get charCount =>
      $composableBuilder(column: $table.charCount, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  $$NovelsTableAnnotationComposer get novelId {
    final $$NovelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.novelId,
      referencedTable: $db.novels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NovelsTableAnnotationComposer(
            $db: $db,
            $table: $db.novels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChaptersTable,
          ChapterRow,
          $$ChaptersTableFilterComposer,
          $$ChaptersTableOrderingComposer,
          $$ChaptersTableAnnotationComposer,
          $$ChaptersTableCreateCompanionBuilder,
          $$ChaptersTableUpdateCompanionBuilder,
          (ChapterRow, $$ChaptersTableReferences),
          ChapterRow,
          PrefetchHooks Function({bool novelId})
        > {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> novelId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> sourceChapterKey = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<ChapterStatus> status = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<int> charCount = const Value.absent(),
                Value<DateTime?> downloadedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> attempts = const Value.absent(),
              }) => ChaptersCompanion(
                id: id,
                novelId: novelId,
                position: position,
                sourceChapterKey: sourceChapterKey,
                title: title,
                url: url,
                status: status,
                body: body,
                charCount: charCount,
                downloadedAt: downloadedAt,
                lastError: lastError,
                attempts: attempts,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int novelId,
                required int position,
                required String sourceChapterKey,
                required String title,
                Value<String?> url = const Value.absent(),
                Value<ChapterStatus> status = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<int> charCount = const Value.absent(),
                Value<DateTime?> downloadedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> attempts = const Value.absent(),
              }) => ChaptersCompanion.insert(
                id: id,
                novelId: novelId,
                position: position,
                sourceChapterKey: sourceChapterKey,
                title: title,
                url: url,
                status: status,
                body: body,
                charCount: charCount,
                downloadedAt: downloadedAt,
                lastError: lastError,
                attempts: attempts,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChaptersTable, ChapterRow>(table),
                  $$ChaptersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({novelId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (novelId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.novelId,
                                referencedTable: $$ChaptersTableReferences
                                    ._novelIdTable(db),
                                referencedColumn: $$ChaptersTableReferences
                                    ._novelIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChaptersTable,
      ChapterRow,
      $$ChaptersTableFilterComposer,
      $$ChaptersTableOrderingComposer,
      $$ChaptersTableAnnotationComposer,
      $$ChaptersTableCreateCompanionBuilder,
      $$ChaptersTableUpdateCompanionBuilder,
      (ChapterRow, $$ChaptersTableReferences),
      ChapterRow,
      PrefetchHooks Function({bool novelId})
    >;
typedef $$VolumesTableCreateCompanionBuilder =
    VolumesCompanion Function({
      Value<int> id,
      required int novelId,
      required int number,
      required int startPosition,
      required int endPosition,
      Value<String?> pdfPath,
      Value<int> pageCount,
      Value<int> byteSize,
      Value<DateTime?> builtAt,
      Value<bool> stale,
      Value<int> lastReadPage,
    });
typedef $$VolumesTableUpdateCompanionBuilder =
    VolumesCompanion Function({
      Value<int> id,
      Value<int> novelId,
      Value<int> number,
      Value<int> startPosition,
      Value<int> endPosition,
      Value<String?> pdfPath,
      Value<int> pageCount,
      Value<int> byteSize,
      Value<DateTime?> builtAt,
      Value<bool> stale,
      Value<int> lastReadPage,
    });

final class $$VolumesTableReferences
    extends BaseReferences<_$AppDatabase, $VolumesTable, VolumeRow> {
  $$VolumesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NovelsTable _novelIdTable(_$AppDatabase db) =>
      db.novels.createAlias('volumes__novel_id__novels__id');

  $$NovelsTableProcessedTableManager get novelId {
    final $_column = $_itemColumn<int>('novel_id')!;

    final manager = $$NovelsTableTableManager(
      $_db,
      $_db.novels,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_novelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VolumesTableFilterComposer
    extends Composer<_$AppDatabase, $VolumesTable> {
  $$VolumesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startPosition => $composableBuilder(
    column: $table.startPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endPosition => $composableBuilder(
    column: $table.endPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pdfPath => $composableBuilder(
    column: $table.pdfPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get builtAt => $composableBuilder(
    column: $table.builtAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReadPage => $composableBuilder(
    column: $table.lastReadPage,
    builder: (column) => ColumnFilters(column),
  );

  $$NovelsTableFilterComposer get novelId {
    final $$NovelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.novelId,
      referencedTable: $db.novels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NovelsTableFilterComposer(
            $db: $db,
            $table: $db.novels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VolumesTableOrderingComposer
    extends Composer<_$AppDatabase, $VolumesTable> {
  $$VolumesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startPosition => $composableBuilder(
    column: $table.startPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endPosition => $composableBuilder(
    column: $table.endPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pdfPath => $composableBuilder(
    column: $table.pdfPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get builtAt => $composableBuilder(
    column: $table.builtAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReadPage => $composableBuilder(
    column: $table.lastReadPage,
    builder: (column) => ColumnOrderings(column),
  );

  $$NovelsTableOrderingComposer get novelId {
    final $$NovelsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.novelId,
      referencedTable: $db.novels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NovelsTableOrderingComposer(
            $db: $db,
            $table: $db.novels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VolumesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VolumesTable> {
  $$VolumesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get startPosition => $composableBuilder(
    column: $table.startPosition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endPosition => $composableBuilder(
    column: $table.endPosition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pdfPath =>
      $composableBuilder(column: $table.pdfPath, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<DateTime> get builtAt =>
      $composableBuilder(column: $table.builtAt, builder: (column) => column);

  GeneratedColumn<bool> get stale =>
      $composableBuilder(column: $table.stale, builder: (column) => column);

  GeneratedColumn<int> get lastReadPage => $composableBuilder(
    column: $table.lastReadPage,
    builder: (column) => column,
  );

  $$NovelsTableAnnotationComposer get novelId {
    final $$NovelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.novelId,
      referencedTable: $db.novels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NovelsTableAnnotationComposer(
            $db: $db,
            $table: $db.novels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VolumesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VolumesTable,
          VolumeRow,
          $$VolumesTableFilterComposer,
          $$VolumesTableOrderingComposer,
          $$VolumesTableAnnotationComposer,
          $$VolumesTableCreateCompanionBuilder,
          $$VolumesTableUpdateCompanionBuilder,
          (VolumeRow, $$VolumesTableReferences),
          VolumeRow,
          PrefetchHooks Function({bool novelId})
        > {
  $$VolumesTableTableManager(_$AppDatabase db, $VolumesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VolumesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VolumesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VolumesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> novelId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<int> startPosition = const Value.absent(),
                Value<int> endPosition = const Value.absent(),
                Value<String?> pdfPath = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<DateTime?> builtAt = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> lastReadPage = const Value.absent(),
              }) => VolumesCompanion(
                id: id,
                novelId: novelId,
                number: number,
                startPosition: startPosition,
                endPosition: endPosition,
                pdfPath: pdfPath,
                pageCount: pageCount,
                byteSize: byteSize,
                builtAt: builtAt,
                stale: stale,
                lastReadPage: lastReadPage,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int novelId,
                required int number,
                required int startPosition,
                required int endPosition,
                Value<String?> pdfPath = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<DateTime?> builtAt = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> lastReadPage = const Value.absent(),
              }) => VolumesCompanion.insert(
                id: id,
                novelId: novelId,
                number: number,
                startPosition: startPosition,
                endPosition: endPosition,
                pdfPath: pdfPath,
                pageCount: pageCount,
                byteSize: byteSize,
                builtAt: builtAt,
                stale: stale,
                lastReadPage: lastReadPage,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VolumesTable, VolumeRow>(table),
                  $$VolumesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({novelId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (novelId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.novelId,
                                referencedTable: $$VolumesTableReferences
                                    ._novelIdTable(db),
                                referencedColumn: $$VolumesTableReferences
                                    ._novelIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VolumesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VolumesTable,
      VolumeRow,
      $$VolumesTableFilterComposer,
      $$VolumesTableOrderingComposer,
      $$VolumesTableAnnotationComposer,
      $$VolumesTableCreateCompanionBuilder,
      $$VolumesTableUpdateCompanionBuilder,
      (VolumeRow, $$VolumesTableReferences),
      VolumeRow,
      PrefetchHooks Function({bool novelId})
    >;
typedef $$JobsTableCreateCompanionBuilder =
    JobsCompanion Function({
      Value<int> id,
      required int novelId,
      Value<JobStatus> status,
      Value<JobBlocker> blocker,
      required int startPosition,
      required int endPosition,
      required int cursor,
      Value<int> delayMs,
      Value<bool> autoBuildPdf,
      Value<int> doneCount,
      Value<int> failedCount,
      Value<int> skippedCount,
      Value<String?> lastError,
      Value<String?> blockerUrl,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$JobsTableUpdateCompanionBuilder =
    JobsCompanion Function({
      Value<int> id,
      Value<int> novelId,
      Value<JobStatus> status,
      Value<JobBlocker> blocker,
      Value<int> startPosition,
      Value<int> endPosition,
      Value<int> cursor,
      Value<int> delayMs,
      Value<bool> autoBuildPdf,
      Value<int> doneCount,
      Value<int> failedCount,
      Value<int> skippedCount,
      Value<String?> lastError,
      Value<String?> blockerUrl,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$JobsTableReferences
    extends BaseReferences<_$AppDatabase, $JobsTable, JobRow> {
  $$JobsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NovelsTable _novelIdTable(_$AppDatabase db) =>
      db.novels.createAlias('jobs__novel_id__novels__id');

  $$NovelsTableProcessedTableManager get novelId {
    final $_column = $_itemColumn<int>('novel_id')!;

    final manager = $$NovelsTableTableManager(
      $_db,
      $_db.novels,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_novelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$JobsTableFilterComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<JobStatus, JobStatus, int> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<JobBlocker, JobBlocker, int> get blocker =>
      $composableBuilder(
        column: $table.blocker,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get startPosition => $composableBuilder(
    column: $table.startPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endPosition => $composableBuilder(
    column: $table.endPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get delayMs => $composableBuilder(
    column: $table.delayMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoBuildPdf => $composableBuilder(
    column: $table.autoBuildPdf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get doneCount => $composableBuilder(
    column: $table.doneCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failedCount => $composableBuilder(
    column: $table.failedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skippedCount => $composableBuilder(
    column: $table.skippedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blockerUrl => $composableBuilder(
    column: $table.blockerUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NovelsTableFilterComposer get novelId {
    final $$NovelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.novelId,
      referencedTable: $db.novels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NovelsTableFilterComposer(
            $db: $db,
            $table: $db.novels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JobsTableOrderingComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blocker => $composableBuilder(
    column: $table.blocker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startPosition => $composableBuilder(
    column: $table.startPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endPosition => $composableBuilder(
    column: $table.endPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get delayMs => $composableBuilder(
    column: $table.delayMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoBuildPdf => $composableBuilder(
    column: $table.autoBuildPdf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get doneCount => $composableBuilder(
    column: $table.doneCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failedCount => $composableBuilder(
    column: $table.failedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skippedCount => $composableBuilder(
    column: $table.skippedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blockerUrl => $composableBuilder(
    column: $table.blockerUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NovelsTableOrderingComposer get novelId {
    final $$NovelsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.novelId,
      referencedTable: $db.novels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NovelsTableOrderingComposer(
            $db: $db,
            $table: $db.novels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<JobStatus, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<JobBlocker, int> get blocker =>
      $composableBuilder(column: $table.blocker, builder: (column) => column);

  GeneratedColumn<int> get startPosition => $composableBuilder(
    column: $table.startPosition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endPosition => $composableBuilder(
    column: $table.endPosition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<int> get delayMs =>
      $composableBuilder(column: $table.delayMs, builder: (column) => column);

  GeneratedColumn<bool> get autoBuildPdf => $composableBuilder(
    column: $table.autoBuildPdf,
    builder: (column) => column,
  );

  GeneratedColumn<int> get doneCount =>
      $composableBuilder(column: $table.doneCount, builder: (column) => column);

  GeneratedColumn<int> get failedCount => $composableBuilder(
    column: $table.failedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get skippedCount => $composableBuilder(
    column: $table.skippedCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get blockerUrl => $composableBuilder(
    column: $table.blockerUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$NovelsTableAnnotationComposer get novelId {
    final $$NovelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.novelId,
      referencedTable: $db.novels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NovelsTableAnnotationComposer(
            $db: $db,
            $table: $db.novels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JobsTable,
          JobRow,
          $$JobsTableFilterComposer,
          $$JobsTableOrderingComposer,
          $$JobsTableAnnotationComposer,
          $$JobsTableCreateCompanionBuilder,
          $$JobsTableUpdateCompanionBuilder,
          (JobRow, $$JobsTableReferences),
          JobRow,
          PrefetchHooks Function({bool novelId})
        > {
  $$JobsTableTableManager(_$AppDatabase db, $JobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> novelId = const Value.absent(),
                Value<JobStatus> status = const Value.absent(),
                Value<JobBlocker> blocker = const Value.absent(),
                Value<int> startPosition = const Value.absent(),
                Value<int> endPosition = const Value.absent(),
                Value<int> cursor = const Value.absent(),
                Value<int> delayMs = const Value.absent(),
                Value<bool> autoBuildPdf = const Value.absent(),
                Value<int> doneCount = const Value.absent(),
                Value<int> failedCount = const Value.absent(),
                Value<int> skippedCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> blockerUrl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => JobsCompanion(
                id: id,
                novelId: novelId,
                status: status,
                blocker: blocker,
                startPosition: startPosition,
                endPosition: endPosition,
                cursor: cursor,
                delayMs: delayMs,
                autoBuildPdf: autoBuildPdf,
                doneCount: doneCount,
                failedCount: failedCount,
                skippedCount: skippedCount,
                lastError: lastError,
                blockerUrl: blockerUrl,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int novelId,
                Value<JobStatus> status = const Value.absent(),
                Value<JobBlocker> blocker = const Value.absent(),
                required int startPosition,
                required int endPosition,
                required int cursor,
                Value<int> delayMs = const Value.absent(),
                Value<bool> autoBuildPdf = const Value.absent(),
                Value<int> doneCount = const Value.absent(),
                Value<int> failedCount = const Value.absent(),
                Value<int> skippedCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> blockerUrl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => JobsCompanion.insert(
                id: id,
                novelId: novelId,
                status: status,
                blocker: blocker,
                startPosition: startPosition,
                endPosition: endPosition,
                cursor: cursor,
                delayMs: delayMs,
                autoBuildPdf: autoBuildPdf,
                doneCount: doneCount,
                failedCount: failedCount,
                skippedCount: skippedCount,
                lastError: lastError,
                blockerUrl: blockerUrl,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JobsTable, JobRow>(table),
                  $$JobsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({novelId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (novelId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.novelId,
                                referencedTable: $$JobsTableReferences
                                    ._novelIdTable(db),
                                referencedColumn: $$JobsTableReferences
                                    ._novelIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$JobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JobsTable,
      JobRow,
      $$JobsTableFilterComposer,
      $$JobsTableOrderingComposer,
      $$JobsTableAnnotationComposer,
      $$JobsTableCreateCompanionBuilder,
      $$JobsTableUpdateCompanionBuilder,
      (JobRow, $$JobsTableReferences),
      JobRow,
      PrefetchHooks Function({bool novelId})
    >;
typedef $$AccountsTableCreateCompanionBuilder =
    AccountsCompanion Function({
      Value<int> id,
      required String sourceId,
      Value<String> username,
      Value<String?> displayName,
      Value<AccountStatus> status,
      Value<bool> hasStoredPassword,
      Value<DateTime?> lastVerifiedAt,
      Value<String?> lastError,
    });
typedef $$AccountsTableUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<int> id,
      Value<String> sourceId,
      Value<String> username,
      Value<String?> displayName,
      Value<AccountStatus> status,
      Value<bool> hasStoredPassword,
      Value<DateTime?> lastVerifiedAt,
      Value<String?> lastError,
    });

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AccountStatus, AccountStatus, int>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get hasStoredPassword => $composableBuilder(
    column: $table.hasStoredPassword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastVerifiedAt => $composableBuilder(
    column: $table.lastVerifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasStoredPassword => $composableBuilder(
    column: $table.hasStoredPassword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastVerifiedAt => $composableBuilder(
    column: $table.lastVerifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<AccountStatus, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get hasStoredPassword => $composableBuilder(
    column: $table.hasStoredPassword,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastVerifiedAt => $composableBuilder(
    column: $table.lastVerifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          AccountRow,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (
            AccountRow,
            BaseReferences<_$AppDatabase, $AccountsTable, AccountRow>,
          ),
          AccountRow,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<AccountStatus> status = const Value.absent(),
                Value<bool> hasStoredPassword = const Value.absent(),
                Value<DateTime?> lastVerifiedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                sourceId: sourceId,
                username: username,
                displayName: displayName,
                status: status,
                hasStoredPassword: hasStoredPassword,
                lastVerifiedAt: lastVerifiedAt,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceId,
                Value<String> username = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<AccountStatus> status = const Value.absent(),
                Value<bool> hasStoredPassword = const Value.absent(),
                Value<DateTime?> lastVerifiedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                sourceId: sourceId,
                username: username,
                displayName: displayName,
                status: status,
                hasStoredPassword: hasStoredPassword,
                lastVerifiedAt: lastVerifiedAt,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, AccountRow>(table),
                  BaseReferences<_$AppDatabase, $AccountsTable, AccountRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      AccountRow,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (AccountRow, BaseReferences<_$AppDatabase, $AccountsTable, AccountRow>),
      AccountRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$NovelsTableTableManager get novels =>
      $$NovelsTableTableManager(_db, _db.novels);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$VolumesTableTableManager get volumes =>
      $$VolumesTableTableManager(_db, _db.volumes);
  $$JobsTableTableManager get jobs => $$JobsTableTableManager(_db, _db.jobs);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
