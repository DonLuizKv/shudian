// This is a generated file - do not edit.
//
// Generated from mihon_backup.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'mihon_backup.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'mihon_backup.pbenum.dart';

class Backup extends $pb.GeneratedMessage {
  factory Backup({
    $core.Iterable<BackupManga>? backupManga,
    $core.Iterable<BackupCategory>? backupCategories,
    $core.Iterable<BackupSource>? backupSources,
    $core.Iterable<BackupPreference>? backupPreferences,
    $core.Iterable<BackupSourcePreferences>? backupSourcePreferences,
    $core.Iterable<BackupExtensionStore>? backupExtensionStores,
  }) {
    final result = Backup._();
    if (backupManga != null) result.backupManga.addAll(backupManga);
    if (backupCategories != null)
      result.backupCategories.addAll(backupCategories);
    if (backupSources != null) result.backupSources.addAll(backupSources);
    if (backupPreferences != null)
      result.backupPreferences.addAll(backupPreferences);
    if (backupSourcePreferences != null)
      result.backupSourcePreferences.addAll(backupSourcePreferences);
    if (backupExtensionStores != null)
      result.backupExtensionStores.addAll(backupExtensionStores);
    return result;
  }

  Backup._();

  factory Backup.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Backup()..mergeFromBuffer(data, registry);
  factory Backup.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Backup()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Backup',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: Backup.$_createMessage)
    ..pPM<BackupManga>(1, _omitFieldNames ? '' : 'backupManga',
        protoName: 'backupManga', subBuilder: BackupManga.$_createMessage)
    ..pPM<BackupCategory>(2, _omitFieldNames ? '' : 'backupCategories',
        protoName: 'backupCategories',
        subBuilder: BackupCategory.$_createMessage)
    ..pPM<BackupSource>(101, _omitFieldNames ? '' : 'backupSources',
        protoName: 'backupSources', subBuilder: BackupSource.$_createMessage)
    ..pPM<BackupPreference>(104, _omitFieldNames ? '' : 'backupPreferences',
        protoName: 'backupPreferences',
        subBuilder: BackupPreference.$_createMessage)
    ..pPM<BackupSourcePreferences>(
        105, _omitFieldNames ? '' : 'backupSourcePreferences',
        protoName: 'backupSourcePreferences',
        subBuilder: BackupSourcePreferences.$_createMessage)
    ..pPM<BackupExtensionStore>(
        106, _omitFieldNames ? '' : 'backupExtensionStores',
        protoName: 'backupExtensionStores',
        subBuilder: BackupExtensionStore.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Backup clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Backup copyWith(void Function(Backup) updates) =>
      super.copyWith((message) => updates(message as Backup)) as Backup;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Backup() / Backup.new instead')
  static Backup create() => Backup._();
  static $pb.GeneratedMessage $_createMessage() => Backup._();
  @$core.override
  Backup createEmptyInstance() => Backup._();
  @$core.pragma('dart2js:noInline')
  static Backup getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Backup>(Backup.$_createMessage);
  static Backup? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<BackupManga> get backupManga => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<BackupCategory> get backupCategories => $_getList(1);

  @$pb.TagNumber(101)
  $pb.PbList<BackupSource> get backupSources => $_getList(2);

  @$pb.TagNumber(104)
  $pb.PbList<BackupPreference> get backupPreferences => $_getList(3);

  @$pb.TagNumber(105)
  $pb.PbList<BackupSourcePreferences> get backupSourcePreferences =>
      $_getList(4);

  @$pb.TagNumber(106)
  $pb.PbList<BackupExtensionStore> get backupExtensionStores => $_getList(5);
}

class BackupManga extends $pb.GeneratedMessage {
  factory BackupManga({
    $fixnum.Int64? source,
    $core.String? url,
    $core.String? title,
    $core.String? artist,
    $core.String? author,
    $core.String? description,
    $core.Iterable<$core.String>? genre,
    $core.int? status,
    $core.String? thumbnailUrl,
    $fixnum.Int64? dateAdded,
    $core.int? viewer,
    $core.Iterable<BackupChapter>? chapters,
    $core.Iterable<$fixnum.Int64>? categories,
    $core.Iterable<BackupTracking>? tracking,
    $core.bool? favorite,
    $core.int? chapterFlags,
    $core.int? viewerFlags,
    $core.Iterable<BackupHistory>? history,
    UpdateStrategy? updateStrategy,
    $fixnum.Int64? favoriteModifiedAt,
    $core.Iterable<$core.String>? excludedScanlators,
    $core.String? notes,
    $core.bool? initialized,
    $core.List<$core.int>? memo,
    $fixnum.Int64? nextUpdate,
  }) {
    final result = BackupManga._();
    if (source != null) result.source = source;
    if (url != null) result.url = url;
    if (title != null) result.title = title;
    if (artist != null) result.artist = artist;
    if (author != null) result.author = author;
    if (description != null) result.description = description;
    if (genre != null) result.genre.addAll(genre);
    if (status != null) result.status = status;
    if (thumbnailUrl != null) result.thumbnailUrl = thumbnailUrl;
    if (dateAdded != null) result.dateAdded = dateAdded;
    if (viewer != null) result.viewer = viewer;
    if (chapters != null) result.chapters.addAll(chapters);
    if (categories != null) result.categories.addAll(categories);
    if (tracking != null) result.tracking.addAll(tracking);
    if (favorite != null) result.favorite = favorite;
    if (chapterFlags != null) result.chapterFlags = chapterFlags;
    if (viewerFlags != null) result.viewerFlags = viewerFlags;
    if (history != null) result.history.addAll(history);
    if (updateStrategy != null) result.updateStrategy = updateStrategy;
    if (favoriteModifiedAt != null)
      result.favoriteModifiedAt = favoriteModifiedAt;
    if (excludedScanlators != null)
      result.excludedScanlators.addAll(excludedScanlators);
    if (notes != null) result.notes = notes;
    if (initialized != null) result.initialized = initialized;
    if (memo != null) result.memo = memo;
    if (nextUpdate != null) result.nextUpdate = nextUpdate;
    return result;
  }

  BackupManga._();

  factory BackupManga.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupManga()..mergeFromBuffer(data, registry);
  factory BackupManga.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupManga()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupManga',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: BackupManga.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'source')
    ..aOS(2, _omitFieldNames ? '' : 'url')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'artist')
    ..aOS(5, _omitFieldNames ? '' : 'author')
    ..aOS(6, _omitFieldNames ? '' : 'description')
    ..pPS(7, _omitFieldNames ? '' : 'genre')
    ..aI(8, _omitFieldNames ? '' : 'status')
    ..aOS(9, _omitFieldNames ? '' : 'thumbnailUrl', protoName: 'thumbnailUrl')
    ..aInt64(13, _omitFieldNames ? '' : 'dateAdded', protoName: 'dateAdded')
    ..aI(14, _omitFieldNames ? '' : 'viewer')
    ..pPM<BackupChapter>(16, _omitFieldNames ? '' : 'chapters',
        subBuilder: BackupChapter.$_createMessage)
    ..p<$fixnum.Int64>(
        17, _omitFieldNames ? '' : 'categories', $pb.PbFieldType.P6)
    ..pPM<BackupTracking>(18, _omitFieldNames ? '' : 'tracking',
        subBuilder: BackupTracking.$_createMessage)
    ..aOB(100, _omitFieldNames ? '' : 'favorite')
    ..aI(101, _omitFieldNames ? '' : 'chapterFlags', protoName: 'chapterFlags')
    ..aI(103, _omitFieldNames ? '' : 'viewerFlags')
    ..pPM<BackupHistory>(104, _omitFieldNames ? '' : 'history',
        subBuilder: BackupHistory.$_createMessage)
    ..aE<UpdateStrategy>(105, _omitFieldNames ? '' : 'updateStrategy',
        protoName: 'updateStrategy', enumValues: UpdateStrategy.values)
    ..aInt64(107, _omitFieldNames ? '' : 'favoriteModifiedAt',
        protoName: 'favoriteModifiedAt')
    ..pPS(108, _omitFieldNames ? '' : 'excludedScanlators',
        protoName: 'excludedScanlators')
    ..aOS(110, _omitFieldNames ? '' : 'notes')
    ..aOB(111, _omitFieldNames ? '' : 'initialized')
    ..a<$core.List<$core.int>>(
        112, _omitFieldNames ? '' : 'memo', $pb.PbFieldType.OY)
    ..aInt64(113, _omitFieldNames ? '' : 'nextUpdate', protoName: 'nextUpdate')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupManga clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupManga copyWith(void Function(BackupManga) updates) =>
      super.copyWith((message) => updates(message as BackupManga))
          as BackupManga;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackupManga() / BackupManga.new instead')
  static BackupManga create() => BackupManga._();
  static $pb.GeneratedMessage $_createMessage() => BackupManga._();
  @$core.override
  BackupManga createEmptyInstance() => BackupManga._();
  @$core.pragma('dart2js:noInline')
  static BackupManga getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackupManga>(
          BackupManga.$_createMessage);
  static BackupManga? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get source => $_getI64(0);
  @$pb.TagNumber(1)
  set source($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSource() => $_has(0);
  @$pb.TagNumber(1)
  void clearSource() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get url => $_getSZ(1);
  @$pb.TagNumber(2)
  set url($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearUrl() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get artist => $_getSZ(3);
  @$pb.TagNumber(4)
  set artist($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasArtist() => $_has(3);
  @$pb.TagNumber(4)
  void clearArtist() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get author => $_getSZ(4);
  @$pb.TagNumber(5)
  set author($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAuthor() => $_has(4);
  @$pb.TagNumber(5)
  void clearAuthor() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get description => $_getSZ(5);
  @$pb.TagNumber(6)
  set description($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDescription() => $_has(5);
  @$pb.TagNumber(6)
  void clearDescription() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get genre => $_getList(6);

  @$pb.TagNumber(8)
  $core.int get status => $_getIZ(7);
  @$pb.TagNumber(8)
  set status($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStatus() => $_has(7);
  @$pb.TagNumber(8)
  void clearStatus() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get thumbnailUrl => $_getSZ(8);
  @$pb.TagNumber(9)
  set thumbnailUrl($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasThumbnailUrl() => $_has(8);
  @$pb.TagNumber(9)
  void clearThumbnailUrl() => $_clearField(9);

  @$pb.TagNumber(13)
  $fixnum.Int64 get dateAdded => $_getI64(9);
  @$pb.TagNumber(13)
  set dateAdded($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(13)
  $core.bool hasDateAdded() => $_has(9);
  @$pb.TagNumber(13)
  void clearDateAdded() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.int get viewer => $_getIZ(10);
  @$pb.TagNumber(14)
  set viewer($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(14)
  $core.bool hasViewer() => $_has(10);
  @$pb.TagNumber(14)
  void clearViewer() => $_clearField(14);

  @$pb.TagNumber(16)
  $pb.PbList<BackupChapter> get chapters => $_getList(11);

  @$pb.TagNumber(17)
  $pb.PbList<$fixnum.Int64> get categories => $_getList(12);

  @$pb.TagNumber(18)
  $pb.PbList<BackupTracking> get tracking => $_getList(13);

  /// Kotlin default true: a backup that leaves it out means "in the library".
  @$pb.TagNumber(100)
  $core.bool get favorite => $_getBF(14);
  @$pb.TagNumber(100)
  set favorite($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(100)
  $core.bool hasFavorite() => $_has(14);
  @$pb.TagNumber(100)
  void clearFavorite() => $_clearField(100);

  @$pb.TagNumber(101)
  $core.int get chapterFlags => $_getIZ(15);
  @$pb.TagNumber(101)
  set chapterFlags($core.int value) => $_setSignedInt32(15, value);
  @$pb.TagNumber(101)
  $core.bool hasChapterFlags() => $_has(15);
  @$pb.TagNumber(101)
  void clearChapterFlags() => $_clearField(101);

  @$pb.TagNumber(103)
  $core.int get viewerFlags => $_getIZ(16);
  @$pb.TagNumber(103)
  set viewerFlags($core.int value) => $_setSignedInt32(16, value);
  @$pb.TagNumber(103)
  $core.bool hasViewerFlags() => $_has(16);
  @$pb.TagNumber(103)
  void clearViewerFlags() => $_clearField(103);

  @$pb.TagNumber(104)
  $pb.PbList<BackupHistory> get history => $_getList(17);

  @$pb.TagNumber(105)
  UpdateStrategy get updateStrategy => $_getN(18);
  @$pb.TagNumber(105)
  set updateStrategy(UpdateStrategy value) => $_setField(105, value);
  @$pb.TagNumber(105)
  $core.bool hasUpdateStrategy() => $_has(18);
  @$pb.TagNumber(105)
  void clearUpdateStrategy() => $_clearField(105);

  @$pb.TagNumber(107)
  $fixnum.Int64 get favoriteModifiedAt => $_getI64(19);
  @$pb.TagNumber(107)
  set favoriteModifiedAt($fixnum.Int64 value) => $_setInt64(19, value);
  @$pb.TagNumber(107)
  $core.bool hasFavoriteModifiedAt() => $_has(19);
  @$pb.TagNumber(107)
  void clearFavoriteModifiedAt() => $_clearField(107);

  @$pb.TagNumber(108)
  $pb.PbList<$core.String> get excludedScanlators => $_getList(20);

  @$pb.TagNumber(110)
  $core.String get notes => $_getSZ(21);
  @$pb.TagNumber(110)
  set notes($core.String value) => $_setString(21, value);
  @$pb.TagNumber(110)
  $core.bool hasNotes() => $_has(21);
  @$pb.TagNumber(110)
  void clearNotes() => $_clearField(110);

  @$pb.TagNumber(111)
  $core.bool get initialized => $_getBF(22);
  @$pb.TagNumber(111)
  set initialized($core.bool value) => $_setBool(22, value);
  @$pb.TagNumber(111)
  $core.bool hasInitialized() => $_has(22);
  @$pb.TagNumber(111)
  void clearInitialized() => $_clearField(111);

  @$pb.TagNumber(112)
  $core.List<$core.int> get memo => $_getN(23);
  @$pb.TagNumber(112)
  set memo($core.List<$core.int> value) => $_setBytes(23, value);
  @$pb.TagNumber(112)
  $core.bool hasMemo() => $_has(23);
  @$pb.TagNumber(112)
  void clearMemo() => $_clearField(112);

  @$pb.TagNumber(113)
  $fixnum.Int64 get nextUpdate => $_getI64(24);
  @$pb.TagNumber(113)
  set nextUpdate($fixnum.Int64 value) => $_setInt64(24, value);
  @$pb.TagNumber(113)
  $core.bool hasNextUpdate() => $_has(24);
  @$pb.TagNumber(113)
  void clearNextUpdate() => $_clearField(113);
}

class BackupChapter extends $pb.GeneratedMessage {
  factory BackupChapter({
    $core.String? url,
    $core.String? name,
    $core.String? scanlator,
    $core.bool? read,
    $core.bool? bookmark,
    $fixnum.Int64? lastPageRead,
    $fixnum.Int64? dateFetch,
    $fixnum.Int64? dateUpload,
    $core.double? chapterNumber,
    $fixnum.Int64? sourceOrder,
    $core.List<$core.int>? memo,
  }) {
    final result = BackupChapter._();
    if (url != null) result.url = url;
    if (name != null) result.name = name;
    if (scanlator != null) result.scanlator = scanlator;
    if (read != null) result.read = read;
    if (bookmark != null) result.bookmark = bookmark;
    if (lastPageRead != null) result.lastPageRead = lastPageRead;
    if (dateFetch != null) result.dateFetch = dateFetch;
    if (dateUpload != null) result.dateUpload = dateUpload;
    if (chapterNumber != null) result.chapterNumber = chapterNumber;
    if (sourceOrder != null) result.sourceOrder = sourceOrder;
    if (memo != null) result.memo = memo;
    return result;
  }

  BackupChapter._();

  factory BackupChapter.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupChapter()..mergeFromBuffer(data, registry);
  factory BackupChapter.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupChapter()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupChapter',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: BackupChapter.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'scanlator')
    ..aOB(4, _omitFieldNames ? '' : 'read')
    ..aOB(5, _omitFieldNames ? '' : 'bookmark')
    ..aInt64(6, _omitFieldNames ? '' : 'lastPageRead',
        protoName: 'lastPageRead')
    ..aInt64(7, _omitFieldNames ? '' : 'dateFetch', protoName: 'dateFetch')
    ..aInt64(8, _omitFieldNames ? '' : 'dateUpload', protoName: 'dateUpload')
    ..aD(9, _omitFieldNames ? '' : 'chapterNumber',
        protoName: 'chapterNumber', fieldType: $pb.PbFieldType.OF)
    ..aInt64(10, _omitFieldNames ? '' : 'sourceOrder', protoName: 'sourceOrder')
    ..a<$core.List<$core.int>>(
        13, _omitFieldNames ? '' : 'memo', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupChapter clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupChapter copyWith(void Function(BackupChapter) updates) =>
      super.copyWith((message) => updates(message as BackupChapter))
          as BackupChapter;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackupChapter() / BackupChapter.new instead')
  static BackupChapter create() => BackupChapter._();
  static $pb.GeneratedMessage $_createMessage() => BackupChapter._();
  @$core.override
  BackupChapter createEmptyInstance() => BackupChapter._();
  @$core.pragma('dart2js:noInline')
  static BackupChapter getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackupChapter>(
          BackupChapter.$_createMessage);
  static BackupChapter? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get scanlator => $_getSZ(2);
  @$pb.TagNumber(3)
  set scanlator($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasScanlator() => $_has(2);
  @$pb.TagNumber(3)
  void clearScanlator() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get read => $_getBF(3);
  @$pb.TagNumber(4)
  set read($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRead() => $_has(3);
  @$pb.TagNumber(4)
  void clearRead() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get bookmark => $_getBF(4);
  @$pb.TagNumber(5)
  set bookmark($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBookmark() => $_has(4);
  @$pb.TagNumber(5)
  void clearBookmark() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get lastPageRead => $_getI64(5);
  @$pb.TagNumber(6)
  set lastPageRead($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLastPageRead() => $_has(5);
  @$pb.TagNumber(6)
  void clearLastPageRead() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get dateFetch => $_getI64(6);
  @$pb.TagNumber(7)
  set dateFetch($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDateFetch() => $_has(6);
  @$pb.TagNumber(7)
  void clearDateFetch() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get dateUpload => $_getI64(7);
  @$pb.TagNumber(8)
  set dateUpload($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDateUpload() => $_has(7);
  @$pb.TagNumber(8)
  void clearDateUpload() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.double get chapterNumber => $_getN(8);
  @$pb.TagNumber(9)
  set chapterNumber($core.double value) => $_setFloat(8, value);
  @$pb.TagNumber(9)
  $core.bool hasChapterNumber() => $_has(8);
  @$pb.TagNumber(9)
  void clearChapterNumber() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get sourceOrder => $_getI64(9);
  @$pb.TagNumber(10)
  set sourceOrder($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasSourceOrder() => $_has(9);
  @$pb.TagNumber(10)
  void clearSourceOrder() => $_clearField(10);

  @$pb.TagNumber(13)
  $core.List<$core.int> get memo => $_getN(10);
  @$pb.TagNumber(13)
  set memo($core.List<$core.int> value) => $_setBytes(10, value);
  @$pb.TagNumber(13)
  $core.bool hasMemo() => $_has(10);
  @$pb.TagNumber(13)
  void clearMemo() => $_clearField(13);
}

class BackupCategory extends $pb.GeneratedMessage {
  factory BackupCategory({
    $core.String? name,
    $fixnum.Int64? order,
    $fixnum.Int64? id,
    $fixnum.Int64? flags,
  }) {
    final result = BackupCategory._();
    if (name != null) result.name = name;
    if (order != null) result.order = order;
    if (id != null) result.id = id;
    if (flags != null) result.flags = flags;
    return result;
  }

  BackupCategory._();

  factory BackupCategory.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupCategory()..mergeFromBuffer(data, registry);
  factory BackupCategory.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupCategory()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupCategory',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: BackupCategory.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aInt64(2, _omitFieldNames ? '' : 'order')
    ..aInt64(3, _omitFieldNames ? '' : 'id')
    ..aInt64(100, _omitFieldNames ? '' : 'flags')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupCategory clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupCategory copyWith(void Function(BackupCategory) updates) =>
      super.copyWith((message) => updates(message as BackupCategory))
          as BackupCategory;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackupCategory() / BackupCategory.new instead')
  static BackupCategory create() => BackupCategory._();
  static $pb.GeneratedMessage $_createMessage() => BackupCategory._();
  @$core.override
  BackupCategory createEmptyInstance() => BackupCategory._();
  @$core.pragma('dart2js:noInline')
  static BackupCategory getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackupCategory>(
          BackupCategory.$_createMessage);
  static BackupCategory? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get order => $_getI64(1);
  @$pb.TagNumber(2)
  set order($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOrder() => $_has(1);
  @$pb.TagNumber(2)
  void clearOrder() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get id => $_getI64(2);
  @$pb.TagNumber(3)
  set id($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasId() => $_has(2);
  @$pb.TagNumber(3)
  void clearId() => $_clearField(3);

  @$pb.TagNumber(100)
  $fixnum.Int64 get flags => $_getI64(3);
  @$pb.TagNumber(100)
  set flags($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(100)
  $core.bool hasFlags() => $_has(3);
  @$pb.TagNumber(100)
  void clearFlags() => $_clearField(100);
}

class BackupTracking extends $pb.GeneratedMessage {
  factory BackupTracking({
    $core.int? syncId,
    $fixnum.Int64? libraryId,
    $core.int? mediaIdInt,
    $core.String? trackingUrl,
    $core.String? title,
    $core.double? lastChapterRead,
    $core.int? totalChapters,
    $core.double? score,
    $core.int? status,
    $fixnum.Int64? startedReadingDate,
    $fixnum.Int64? finishedReadingDate,
    $core.bool? private,
    $fixnum.Int64? mediaId,
  }) {
    final result = BackupTracking._();
    if (syncId != null) result.syncId = syncId;
    if (libraryId != null) result.libraryId = libraryId;
    if (mediaIdInt != null) result.mediaIdInt = mediaIdInt;
    if (trackingUrl != null) result.trackingUrl = trackingUrl;
    if (title != null) result.title = title;
    if (lastChapterRead != null) result.lastChapterRead = lastChapterRead;
    if (totalChapters != null) result.totalChapters = totalChapters;
    if (score != null) result.score = score;
    if (status != null) result.status = status;
    if (startedReadingDate != null)
      result.startedReadingDate = startedReadingDate;
    if (finishedReadingDate != null)
      result.finishedReadingDate = finishedReadingDate;
    if (private != null) result.private = private;
    if (mediaId != null) result.mediaId = mediaId;
    return result;
  }

  BackupTracking._();

  factory BackupTracking.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupTracking()..mergeFromBuffer(data, registry);
  factory BackupTracking.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupTracking()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupTracking',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: BackupTracking.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'syncId', protoName: 'syncId')
    ..aInt64(2, _omitFieldNames ? '' : 'libraryId', protoName: 'libraryId')
    ..aI(3, _omitFieldNames ? '' : 'mediaIdInt', protoName: 'mediaIdInt')
    ..aOS(4, _omitFieldNames ? '' : 'trackingUrl', protoName: 'trackingUrl')
    ..aOS(5, _omitFieldNames ? '' : 'title')
    ..aD(6, _omitFieldNames ? '' : 'lastChapterRead',
        protoName: 'lastChapterRead', fieldType: $pb.PbFieldType.OF)
    ..aI(7, _omitFieldNames ? '' : 'totalChapters', protoName: 'totalChapters')
    ..aD(8, _omitFieldNames ? '' : 'score', fieldType: $pb.PbFieldType.OF)
    ..aI(9, _omitFieldNames ? '' : 'status')
    ..aInt64(10, _omitFieldNames ? '' : 'startedReadingDate',
        protoName: 'startedReadingDate')
    ..aInt64(11, _omitFieldNames ? '' : 'finishedReadingDate',
        protoName: 'finishedReadingDate')
    ..aOB(12, _omitFieldNames ? '' : 'private')
    ..aInt64(100, _omitFieldNames ? '' : 'mediaId', protoName: 'mediaId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupTracking clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupTracking copyWith(void Function(BackupTracking) updates) =>
      super.copyWith((message) => updates(message as BackupTracking))
          as BackupTracking;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackupTracking() / BackupTracking.new instead')
  static BackupTracking create() => BackupTracking._();
  static $pb.GeneratedMessage $_createMessage() => BackupTracking._();
  @$core.override
  BackupTracking createEmptyInstance() => BackupTracking._();
  @$core.pragma('dart2js:noInline')
  static BackupTracking getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackupTracking>(
          BackupTracking.$_createMessage);
  static BackupTracking? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get syncId => $_getIZ(0);
  @$pb.TagNumber(1)
  set syncId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSyncId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSyncId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get libraryId => $_getI64(1);
  @$pb.TagNumber(2)
  set libraryId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLibraryId() => $_has(1);
  @$pb.TagNumber(2)
  void clearLibraryId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get mediaIdInt => $_getIZ(2);
  @$pb.TagNumber(3)
  set mediaIdInt($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMediaIdInt() => $_has(2);
  @$pb.TagNumber(3)
  void clearMediaIdInt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get trackingUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set trackingUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTrackingUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearTrackingUrl() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get title => $_getSZ(4);
  @$pb.TagNumber(5)
  set title($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTitle() => $_has(4);
  @$pb.TagNumber(5)
  void clearTitle() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get lastChapterRead => $_getN(5);
  @$pb.TagNumber(6)
  set lastChapterRead($core.double value) => $_setFloat(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLastChapterRead() => $_has(5);
  @$pb.TagNumber(6)
  void clearLastChapterRead() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get totalChapters => $_getIZ(6);
  @$pb.TagNumber(7)
  set totalChapters($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTotalChapters() => $_has(6);
  @$pb.TagNumber(7)
  void clearTotalChapters() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.double get score => $_getN(7);
  @$pb.TagNumber(8)
  set score($core.double value) => $_setFloat(7, value);
  @$pb.TagNumber(8)
  $core.bool hasScore() => $_has(7);
  @$pb.TagNumber(8)
  void clearScore() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get status => $_getIZ(8);
  @$pb.TagNumber(9)
  set status($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasStatus() => $_has(8);
  @$pb.TagNumber(9)
  void clearStatus() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get startedReadingDate => $_getI64(9);
  @$pb.TagNumber(10)
  set startedReadingDate($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasStartedReadingDate() => $_has(9);
  @$pb.TagNumber(10)
  void clearStartedReadingDate() => $_clearField(10);

  @$pb.TagNumber(11)
  $fixnum.Int64 get finishedReadingDate => $_getI64(10);
  @$pb.TagNumber(11)
  set finishedReadingDate($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasFinishedReadingDate() => $_has(10);
  @$pb.TagNumber(11)
  void clearFinishedReadingDate() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.bool get private => $_getBF(11);
  @$pb.TagNumber(12)
  set private($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasPrivate() => $_has(11);
  @$pb.TagNumber(12)
  void clearPrivate() => $_clearField(12);

  @$pb.TagNumber(100)
  $fixnum.Int64 get mediaId => $_getI64(12);
  @$pb.TagNumber(100)
  set mediaId($fixnum.Int64 value) => $_setInt64(12, value);
  @$pb.TagNumber(100)
  $core.bool hasMediaId() => $_has(12);
  @$pb.TagNumber(100)
  void clearMediaId() => $_clearField(100);
}

class BackupHistory extends $pb.GeneratedMessage {
  factory BackupHistory({
    $core.String? url,
    $fixnum.Int64? lastRead,
    $fixnum.Int64? readDuration,
  }) {
    final result = BackupHistory._();
    if (url != null) result.url = url;
    if (lastRead != null) result.lastRead = lastRead;
    if (readDuration != null) result.readDuration = readDuration;
    return result;
  }

  BackupHistory._();

  factory BackupHistory.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupHistory()..mergeFromBuffer(data, registry);
  factory BackupHistory.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupHistory()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupHistory',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: BackupHistory.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..aInt64(2, _omitFieldNames ? '' : 'lastRead', protoName: 'lastRead')
    ..aInt64(3, _omitFieldNames ? '' : 'readDuration',
        protoName: 'readDuration')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupHistory clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupHistory copyWith(void Function(BackupHistory) updates) =>
      super.copyWith((message) => updates(message as BackupHistory))
          as BackupHistory;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackupHistory() / BackupHistory.new instead')
  static BackupHistory create() => BackupHistory._();
  static $pb.GeneratedMessage $_createMessage() => BackupHistory._();
  @$core.override
  BackupHistory createEmptyInstance() => BackupHistory._();
  @$core.pragma('dart2js:noInline')
  static BackupHistory getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackupHistory>(
          BackupHistory.$_createMessage);
  static BackupHistory? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get lastRead => $_getI64(1);
  @$pb.TagNumber(2)
  set lastRead($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLastRead() => $_has(1);
  @$pb.TagNumber(2)
  void clearLastRead() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get readDuration => $_getI64(2);
  @$pb.TagNumber(3)
  set readDuration($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReadDuration() => $_has(2);
  @$pb.TagNumber(3)
  void clearReadDuration() => $_clearField(3);
}

class BackupSource extends $pb.GeneratedMessage {
  factory BackupSource({
    $core.String? name,
    $fixnum.Int64? sourceId,
  }) {
    final result = BackupSource._();
    if (name != null) result.name = name;
    if (sourceId != null) result.sourceId = sourceId;
    return result;
  }

  BackupSource._();

  factory BackupSource.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupSource()..mergeFromBuffer(data, registry);
  factory BackupSource.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupSource()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupSource',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: BackupSource.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aInt64(2, _omitFieldNames ? '' : 'sourceId', protoName: 'sourceId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupSource clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupSource copyWith(void Function(BackupSource) updates) =>
      super.copyWith((message) => updates(message as BackupSource))
          as BackupSource;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackupSource() / BackupSource.new instead')
  static BackupSource create() => BackupSource._();
  static $pb.GeneratedMessage $_createMessage() => BackupSource._();
  @$core.override
  BackupSource createEmptyInstance() => BackupSource._();
  @$core.pragma('dart2js:noInline')
  static BackupSource getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackupSource>(
          BackupSource.$_createMessage);
  static BackupSource? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get sourceId => $_getI64(1);
  @$pb.TagNumber(2)
  set sourceId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSourceId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSourceId() => $_clearField(2);
}

class BackupPreference extends $pb.GeneratedMessage {
  factory BackupPreference({
    $core.String? key,
    PreferenceValue? value,
  }) {
    final result = BackupPreference._();
    if (key != null) result.key = key;
    if (value != null) result.value = value;
    return result;
  }

  BackupPreference._();

  factory BackupPreference.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupPreference()..mergeFromBuffer(data, registry);
  factory BackupPreference.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupPreference()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupPreference',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: BackupPreference.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aOM<PreferenceValue>(2, _omitFieldNames ? '' : 'value',
        subBuilder: PreferenceValue.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupPreference clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupPreference copyWith(void Function(BackupPreference) updates) =>
      super.copyWith((message) => updates(message as BackupPreference))
          as BackupPreference;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BackupPreference() / BackupPreference.new instead')
  static BackupPreference create() => BackupPreference._();
  static $pb.GeneratedMessage $_createMessage() => BackupPreference._();
  @$core.override
  BackupPreference createEmptyInstance() => BackupPreference._();
  @$core.pragma('dart2js:noInline')
  static BackupPreference getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BackupPreference>(
          BackupPreference.$_createMessage);
  static BackupPreference? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  @$pb.TagNumber(2)
  PreferenceValue get value => $_getN(1);
  @$pb.TagNumber(2)
  set value(PreferenceValue value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearValue() => $_clearField(2);
  @$pb.TagNumber(2)
  PreferenceValue ensureValue() => $_ensure(1);
}

/// PreferenceValue is a sealed Kotlin class. kotlinx.serialization writes a
/// polymorphic value as its class name (1) and the encoded subclass (2).
/// Shudian does not read preferences; the value stays as raw bytes.
class PreferenceValue extends $pb.GeneratedMessage {
  factory PreferenceValue({
    $core.String? type,
    $core.List<$core.int>? value,
  }) {
    final result = PreferenceValue._();
    if (type != null) result.type = type;
    if (value != null) result.value = value;
    return result;
  }

  PreferenceValue._();

  factory PreferenceValue.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreferenceValue()..mergeFromBuffer(data, registry);
  factory PreferenceValue.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreferenceValue()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PreferenceValue',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: PreferenceValue.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'value', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreferenceValue clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreferenceValue copyWith(void Function(PreferenceValue) updates) =>
      super.copyWith((message) => updates(message as PreferenceValue))
          as PreferenceValue;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PreferenceValue() / PreferenceValue.new instead')
  static PreferenceValue create() => PreferenceValue._();
  static $pb.GeneratedMessage $_createMessage() => PreferenceValue._();
  @$core.override
  PreferenceValue createEmptyInstance() => PreferenceValue._();
  @$core.pragma('dart2js:noInline')
  static PreferenceValue getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PreferenceValue>(
          PreferenceValue.$_createMessage);
  static PreferenceValue? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get value => $_getN(1);
  @$pb.TagNumber(2)
  set value($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearValue() => $_clearField(2);
}

class BackupSourcePreferences extends $pb.GeneratedMessage {
  factory BackupSourcePreferences({
    $core.String? sourceKey,
    $core.Iterable<BackupPreference>? prefs,
  }) {
    final result = BackupSourcePreferences._();
    if (sourceKey != null) result.sourceKey = sourceKey;
    if (prefs != null) result.prefs.addAll(prefs);
    return result;
  }

  BackupSourcePreferences._();

  factory BackupSourcePreferences.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupSourcePreferences()..mergeFromBuffer(data, registry);
  factory BackupSourcePreferences.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupSourcePreferences()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupSourcePreferences',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: BackupSourcePreferences.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sourceKey', protoName: 'sourceKey')
    ..pPM<BackupPreference>(2, _omitFieldNames ? '' : 'prefs',
        subBuilder: BackupPreference.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupSourcePreferences clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupSourcePreferences copyWith(
          void Function(BackupSourcePreferences) updates) =>
      super.copyWith((message) => updates(message as BackupSourcePreferences))
          as BackupSourcePreferences;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use BackupSourcePreferences() / BackupSourcePreferences.new instead')
  static BackupSourcePreferences create() => BackupSourcePreferences._();
  static $pb.GeneratedMessage $_createMessage() => BackupSourcePreferences._();
  @$core.override
  BackupSourcePreferences createEmptyInstance() => BackupSourcePreferences._();
  @$core.pragma('dart2js:noInline')
  static BackupSourcePreferences getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BackupSourcePreferences>(
          BackupSourcePreferences.$_createMessage);
  static BackupSourcePreferences? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sourceKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set sourceKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSourceKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearSourceKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<BackupPreference> get prefs => $_getList(1);
}

class BackupExtensionStore extends $pb.GeneratedMessage {
  factory BackupExtensionStore({
    $core.String? indexUrl,
    $core.String? name,
    $core.String? badgeLabel,
    $core.String? contactWebsite,
    $core.String? signingKey,
    $core.String? contactDiscord,
    $core.bool? isLegacy,
    $core.String? extensionListUrl,
  }) {
    final result = BackupExtensionStore._();
    if (indexUrl != null) result.indexUrl = indexUrl;
    if (name != null) result.name = name;
    if (badgeLabel != null) result.badgeLabel = badgeLabel;
    if (contactWebsite != null) result.contactWebsite = contactWebsite;
    if (signingKey != null) result.signingKey = signingKey;
    if (contactDiscord != null) result.contactDiscord = contactDiscord;
    if (isLegacy != null) result.isLegacy = isLegacy;
    if (extensionListUrl != null) result.extensionListUrl = extensionListUrl;
    return result;
  }

  BackupExtensionStore._();

  factory BackupExtensionStore.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupExtensionStore()..mergeFromBuffer(data, registry);
  factory BackupExtensionStore.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupExtensionStore()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupExtensionStore',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'mihon'),
      createEmptyInstance: BackupExtensionStore.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'indexUrl', protoName: 'indexUrl')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'badgeLabel', protoName: 'badgeLabel')
    ..aOS(4, _omitFieldNames ? '' : 'contactWebsite',
        protoName: 'contactWebsite')
    ..aOS(5, _omitFieldNames ? '' : 'signingKey', protoName: 'signingKey')
    ..aOS(6, _omitFieldNames ? '' : 'contactDiscord',
        protoName: 'contactDiscord')
    ..aOB(7, _omitFieldNames ? '' : 'isLegacy', protoName: 'isLegacy')
    ..aOS(8, _omitFieldNames ? '' : 'extensionListUrl',
        protoName: 'extensionListUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupExtensionStore clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupExtensionStore copyWith(void Function(BackupExtensionStore) updates) =>
      super.copyWith((message) => updates(message as BackupExtensionStore))
          as BackupExtensionStore;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use BackupExtensionStore() / BackupExtensionStore.new instead')
  static BackupExtensionStore create() => BackupExtensionStore._();
  static $pb.GeneratedMessage $_createMessage() => BackupExtensionStore._();
  @$core.override
  BackupExtensionStore createEmptyInstance() => BackupExtensionStore._();
  @$core.pragma('dart2js:noInline')
  static BackupExtensionStore getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BackupExtensionStore>(
          BackupExtensionStore.$_createMessage);
  static BackupExtensionStore? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get indexUrl => $_getSZ(0);
  @$pb.TagNumber(1)
  set indexUrl($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIndexUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearIndexUrl() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get badgeLabel => $_getSZ(2);
  @$pb.TagNumber(3)
  set badgeLabel($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBadgeLabel() => $_has(2);
  @$pb.TagNumber(3)
  void clearBadgeLabel() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get contactWebsite => $_getSZ(3);
  @$pb.TagNumber(4)
  set contactWebsite($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasContactWebsite() => $_has(3);
  @$pb.TagNumber(4)
  void clearContactWebsite() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get signingKey => $_getSZ(4);
  @$pb.TagNumber(5)
  set signingKey($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSigningKey() => $_has(4);
  @$pb.TagNumber(5)
  void clearSigningKey() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get contactDiscord => $_getSZ(5);
  @$pb.TagNumber(6)
  set contactDiscord($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasContactDiscord() => $_has(5);
  @$pb.TagNumber(6)
  void clearContactDiscord() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get isLegacy => $_getBF(6);
  @$pb.TagNumber(7)
  set isLegacy($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIsLegacy() => $_has(6);
  @$pb.TagNumber(7)
  void clearIsLegacy() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get extensionListUrl => $_getSZ(7);
  @$pb.TagNumber(8)
  set extensionListUrl($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasExtensionListUrl() => $_has(7);
  @$pb.TagNumber(8)
  void clearExtensionListUrl() => $_clearField(8);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
