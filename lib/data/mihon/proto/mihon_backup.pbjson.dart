// This is a generated file - do not edit.
//
// Generated from mihon_backup.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use updateStrategyDescriptor instead')
const UpdateStrategy$json = {
  '1': 'UpdateStrategy',
  '2': [
    {'1': 'ALWAYS_UPDATE', '2': 0},
    {'1': 'ONLY_FETCH_ONCE', '2': 1},
  ],
};

/// Descriptor for `UpdateStrategy`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List updateStrategyDescriptor = $convert.base64Decode(
    'Cg5VcGRhdGVTdHJhdGVneRIRCg1BTFdBWVNfVVBEQVRFEAASEwoPT05MWV9GRVRDSF9PTkNFEA'
    'E=');

@$core.Deprecated('Use backupDescriptor instead')
const Backup$json = {
  '1': 'Backup',
  '2': [
    {
      '1': 'backupManga',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupManga',
      '10': 'backupManga'
    },
    {
      '1': 'backupCategories',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupCategory',
      '10': 'backupCategories'
    },
    {
      '1': 'backupSources',
      '3': 101,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupSource',
      '10': 'backupSources'
    },
    {
      '1': 'backupPreferences',
      '3': 104,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupPreference',
      '10': 'backupPreferences'
    },
    {
      '1': 'backupSourcePreferences',
      '3': 105,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupSourcePreferences',
      '10': 'backupSourcePreferences'
    },
    {
      '1': 'backupExtensionStores',
      '3': 106,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupExtensionStore',
      '10': 'backupExtensionStores'
    },
  ],
  '9': [
    {'1': 100, '2': 101},
  ],
};

/// Descriptor for `Backup`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupDescriptor = $convert.base64Decode(
    'CgZCYWNrdXASNAoLYmFja3VwTWFuZ2EYASADKAsyEi5taWhvbi5CYWNrdXBNYW5nYVILYmFja3'
    'VwTWFuZ2ESQQoQYmFja3VwQ2F0ZWdvcmllcxgCIAMoCzIVLm1paG9uLkJhY2t1cENhdGVnb3J5'
    'UhBiYWNrdXBDYXRlZ29yaWVzEjkKDWJhY2t1cFNvdXJjZXMYZSADKAsyEy5taWhvbi5CYWNrdX'
    'BTb3VyY2VSDWJhY2t1cFNvdXJjZXMSRQoRYmFja3VwUHJlZmVyZW5jZXMYaCADKAsyFy5taWhv'
    'bi5CYWNrdXBQcmVmZXJlbmNlUhFiYWNrdXBQcmVmZXJlbmNlcxJYChdiYWNrdXBTb3VyY2VQcm'
    'VmZXJlbmNlcxhpIAMoCzIeLm1paG9uLkJhY2t1cFNvdXJjZVByZWZlcmVuY2VzUhdiYWNrdXBT'
    'b3VyY2VQcmVmZXJlbmNlcxJRChViYWNrdXBFeHRlbnNpb25TdG9yZXMYaiADKAsyGy5taWhvbi'
    '5CYWNrdXBFeHRlbnNpb25TdG9yZVIVYmFja3VwRXh0ZW5zaW9uU3RvcmVzSgQIZBBl');

@$core.Deprecated('Use backupMangaDescriptor instead')
const BackupManga$json = {
  '1': 'BackupManga',
  '2': [
    {'1': 'source', '3': 1, '4': 1, '5': 3, '10': 'source'},
    {'1': 'url', '3': 2, '4': 1, '5': 9, '10': 'url'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'artist', '3': 4, '4': 1, '5': 9, '9': 0, '10': 'artist', '17': true},
    {'1': 'author', '3': 5, '4': 1, '5': 9, '9': 1, '10': 'author', '17': true},
    {
      '1': 'description',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 2,
      '10': 'description',
      '17': true
    },
    {'1': 'genre', '3': 7, '4': 3, '5': 9, '10': 'genre'},
    {'1': 'status', '3': 8, '4': 1, '5': 5, '10': 'status'},
    {
      '1': 'thumbnailUrl',
      '3': 9,
      '4': 1,
      '5': 9,
      '9': 3,
      '10': 'thumbnailUrl',
      '17': true
    },
    {'1': 'dateAdded', '3': 13, '4': 1, '5': 3, '10': 'dateAdded'},
    {'1': 'viewer', '3': 14, '4': 1, '5': 5, '10': 'viewer'},
    {
      '1': 'chapters',
      '3': 16,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupChapter',
      '10': 'chapters'
    },
    {
      '1': 'categories',
      '3': 17,
      '4': 3,
      '5': 3,
      '8': {'2': false},
      '10': 'categories',
    },
    {
      '1': 'tracking',
      '3': 18,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupTracking',
      '10': 'tracking'
    },
    {
      '1': 'favorite',
      '3': 100,
      '4': 1,
      '5': 8,
      '9': 4,
      '10': 'favorite',
      '17': true
    },
    {'1': 'chapterFlags', '3': 101, '4': 1, '5': 5, '10': 'chapterFlags'},
    {
      '1': 'viewer_flags',
      '3': 103,
      '4': 1,
      '5': 5,
      '9': 5,
      '10': 'viewerFlags',
      '17': true
    },
    {
      '1': 'history',
      '3': 104,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupHistory',
      '10': 'history'
    },
    {
      '1': 'updateStrategy',
      '3': 105,
      '4': 1,
      '5': 14,
      '6': '.mihon.UpdateStrategy',
      '10': 'updateStrategy'
    },
    {
      '1': 'favoriteModifiedAt',
      '3': 107,
      '4': 1,
      '5': 3,
      '9': 6,
      '10': 'favoriteModifiedAt',
      '17': true
    },
    {
      '1': 'excludedScanlators',
      '3': 108,
      '4': 3,
      '5': 9,
      '10': 'excludedScanlators'
    },
    {'1': 'notes', '3': 110, '4': 1, '5': 9, '10': 'notes'},
    {'1': 'initialized', '3': 111, '4': 1, '5': 8, '10': 'initialized'},
    {'1': 'memo', '3': 112, '4': 1, '5': 12, '10': 'memo'},
    {'1': 'nextUpdate', '3': 113, '4': 1, '5': 3, '10': 'nextUpdate'},
  ],
  '8': [
    {'1': '_artist'},
    {'1': '_author'},
    {'1': '_description'},
    {'1': '_thumbnailUrl'},
    {'1': '_favorite'},
    {'1': '_viewer_flags'},
    {'1': '_favoriteModifiedAt'},
  ],
  '9': [
    {'1': 10, '2': 11},
    {'1': 11, '2': 12},
    {'1': 12, '2': 13},
    {'1': 15, '2': 16},
    {'1': 102, '2': 103},
    {'1': 106, '2': 107},
    {'1': 109, '2': 110},
  ],
};

/// Descriptor for `BackupManga`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupMangaDescriptor = $convert.base64Decode(
    'CgtCYWNrdXBNYW5nYRIWCgZzb3VyY2UYASABKANSBnNvdXJjZRIQCgN1cmwYAiABKAlSA3VybB'
    'IUCgV0aXRsZRgDIAEoCVIFdGl0bGUSGwoGYXJ0aXN0GAQgASgJSABSBmFydGlzdIgBARIbCgZh'
    'dXRob3IYBSABKAlIAVIGYXV0aG9yiAEBEiUKC2Rlc2NyaXB0aW9uGAYgASgJSAJSC2Rlc2NyaX'
    'B0aW9uiAEBEhQKBWdlbnJlGAcgAygJUgVnZW5yZRIWCgZzdGF0dXMYCCABKAVSBnN0YXR1cxIn'
    'Cgx0aHVtYm5haWxVcmwYCSABKAlIA1IMdGh1bWJuYWlsVXJsiAEBEhwKCWRhdGVBZGRlZBgNIA'
    'EoA1IJZGF0ZUFkZGVkEhYKBnZpZXdlchgOIAEoBVIGdmlld2VyEjAKCGNoYXB0ZXJzGBAgAygL'
    'MhQubWlob24uQmFja3VwQ2hhcHRlclIIY2hhcHRlcnMSIgoKY2F0ZWdvcmllcxgRIAMoA0ICEA'
    'BSCmNhdGVnb3JpZXMSMQoIdHJhY2tpbmcYEiADKAsyFS5taWhvbi5CYWNrdXBUcmFja2luZ1II'
    'dHJhY2tpbmcSHwoIZmF2b3JpdGUYZCABKAhIBFIIZmF2b3JpdGWIAQESIgoMY2hhcHRlckZsYW'
    'dzGGUgASgFUgxjaGFwdGVyRmxhZ3MSJgoMdmlld2VyX2ZsYWdzGGcgASgFSAVSC3ZpZXdlckZs'
    'YWdziAEBEi4KB2hpc3RvcnkYaCADKAsyFC5taWhvbi5CYWNrdXBIaXN0b3J5UgdoaXN0b3J5Ej'
    '0KDnVwZGF0ZVN0cmF0ZWd5GGkgASgOMhUubWlob24uVXBkYXRlU3RyYXRlZ3lSDnVwZGF0ZVN0'
    'cmF0ZWd5EjMKEmZhdm9yaXRlTW9kaWZpZWRBdBhrIAEoA0gGUhJmYXZvcml0ZU1vZGlmaWVkQX'
    'SIAQESLgoSZXhjbHVkZWRTY2FubGF0b3JzGGwgAygJUhJleGNsdWRlZFNjYW5sYXRvcnMSFAoF'
    'bm90ZXMYbiABKAlSBW5vdGVzEiAKC2luaXRpYWxpemVkGG8gASgIUgtpbml0aWFsaXplZBISCg'
    'RtZW1vGHAgASgMUgRtZW1vEh4KCm5leHRVcGRhdGUYcSABKANSCm5leHRVcGRhdGVCCQoHX2Fy'
    'dGlzdEIJCgdfYXV0aG9yQg4KDF9kZXNjcmlwdGlvbkIPCg1fdGh1bWJuYWlsVXJsQgsKCV9mYX'
    'Zvcml0ZUIPCg1fdmlld2VyX2ZsYWdzQhUKE19mYXZvcml0ZU1vZGlmaWVkQXRKBAgKEAtKBAgL'
    'EAxKBAgMEA1KBAgPEBBKBAhmEGdKBAhqEGtKBAhtEG4=');

@$core.Deprecated('Use backupChapterDescriptor instead')
const BackupChapter$json = {
  '1': 'BackupChapter',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'scanlator',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'scanlator',
      '17': true
    },
    {'1': 'read', '3': 4, '4': 1, '5': 8, '10': 'read'},
    {'1': 'bookmark', '3': 5, '4': 1, '5': 8, '10': 'bookmark'},
    {'1': 'lastPageRead', '3': 6, '4': 1, '5': 3, '10': 'lastPageRead'},
    {'1': 'dateFetch', '3': 7, '4': 1, '5': 3, '10': 'dateFetch'},
    {'1': 'dateUpload', '3': 8, '4': 1, '5': 3, '10': 'dateUpload'},
    {'1': 'chapterNumber', '3': 9, '4': 1, '5': 2, '10': 'chapterNumber'},
    {'1': 'sourceOrder', '3': 10, '4': 1, '5': 3, '10': 'sourceOrder'},
    {'1': 'memo', '3': 13, '4': 1, '5': 12, '10': 'memo'},
  ],
  '8': [
    {'1': '_scanlator'},
  ],
  '9': [
    {'1': 11, '2': 12},
    {'1': 12, '2': 13},
  ],
};

/// Descriptor for `BackupChapter`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupChapterDescriptor = $convert.base64Decode(
    'Cg1CYWNrdXBDaGFwdGVyEhAKA3VybBgBIAEoCVIDdXJsEhIKBG5hbWUYAiABKAlSBG5hbWUSIQ'
    'oJc2NhbmxhdG9yGAMgASgJSABSCXNjYW5sYXRvcogBARISCgRyZWFkGAQgASgIUgRyZWFkEhoK'
    'CGJvb2ttYXJrGAUgASgIUghib29rbWFyaxIiCgxsYXN0UGFnZVJlYWQYBiABKANSDGxhc3RQYW'
    'dlUmVhZBIcCglkYXRlRmV0Y2gYByABKANSCWRhdGVGZXRjaBIeCgpkYXRlVXBsb2FkGAggASgD'
    'UgpkYXRlVXBsb2FkEiQKDWNoYXB0ZXJOdW1iZXIYCSABKAJSDWNoYXB0ZXJOdW1iZXISIAoLc2'
    '91cmNlT3JkZXIYCiABKANSC3NvdXJjZU9yZGVyEhIKBG1lbW8YDSABKAxSBG1lbW9CDAoKX3Nj'
    'YW5sYXRvckoECAsQDEoECAwQDQ==');

@$core.Deprecated('Use backupCategoryDescriptor instead')
const BackupCategory$json = {
  '1': 'BackupCategory',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'order', '3': 2, '4': 1, '5': 3, '10': 'order'},
    {'1': 'id', '3': 3, '4': 1, '5': 3, '10': 'id'},
    {'1': 'flags', '3': 100, '4': 1, '5': 3, '10': 'flags'},
  ],
};

/// Descriptor for `BackupCategory`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupCategoryDescriptor = $convert.base64Decode(
    'Cg5CYWNrdXBDYXRlZ29yeRISCgRuYW1lGAEgASgJUgRuYW1lEhQKBW9yZGVyGAIgASgDUgVvcm'
    'RlchIOCgJpZBgDIAEoA1ICaWQSFAoFZmxhZ3MYZCABKANSBWZsYWdz');

@$core.Deprecated('Use backupTrackingDescriptor instead')
const BackupTracking$json = {
  '1': 'BackupTracking',
  '2': [
    {'1': 'syncId', '3': 1, '4': 1, '5': 5, '10': 'syncId'},
    {'1': 'libraryId', '3': 2, '4': 1, '5': 3, '10': 'libraryId'},
    {'1': 'mediaIdInt', '3': 3, '4': 1, '5': 5, '10': 'mediaIdInt'},
    {'1': 'trackingUrl', '3': 4, '4': 1, '5': 9, '10': 'trackingUrl'},
    {'1': 'title', '3': 5, '4': 1, '5': 9, '10': 'title'},
    {'1': 'lastChapterRead', '3': 6, '4': 1, '5': 2, '10': 'lastChapterRead'},
    {'1': 'totalChapters', '3': 7, '4': 1, '5': 5, '10': 'totalChapters'},
    {'1': 'score', '3': 8, '4': 1, '5': 2, '10': 'score'},
    {'1': 'status', '3': 9, '4': 1, '5': 5, '10': 'status'},
    {
      '1': 'startedReadingDate',
      '3': 10,
      '4': 1,
      '5': 3,
      '10': 'startedReadingDate'
    },
    {
      '1': 'finishedReadingDate',
      '3': 11,
      '4': 1,
      '5': 3,
      '10': 'finishedReadingDate'
    },
    {'1': 'private', '3': 12, '4': 1, '5': 8, '10': 'private'},
    {'1': 'mediaId', '3': 100, '4': 1, '5': 3, '10': 'mediaId'},
  ],
};

/// Descriptor for `BackupTracking`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupTrackingDescriptor = $convert.base64Decode(
    'Cg5CYWNrdXBUcmFja2luZxIWCgZzeW5jSWQYASABKAVSBnN5bmNJZBIcCglsaWJyYXJ5SWQYAi'
    'ABKANSCWxpYnJhcnlJZBIeCgptZWRpYUlkSW50GAMgASgFUgptZWRpYUlkSW50EiAKC3RyYWNr'
    'aW5nVXJsGAQgASgJUgt0cmFja2luZ1VybBIUCgV0aXRsZRgFIAEoCVIFdGl0bGUSKAoPbGFzdE'
    'NoYXB0ZXJSZWFkGAYgASgCUg9sYXN0Q2hhcHRlclJlYWQSJAoNdG90YWxDaGFwdGVycxgHIAEo'
    'BVINdG90YWxDaGFwdGVycxIUCgVzY29yZRgIIAEoAlIFc2NvcmUSFgoGc3RhdHVzGAkgASgFUg'
    'ZzdGF0dXMSLgoSc3RhcnRlZFJlYWRpbmdEYXRlGAogASgDUhJzdGFydGVkUmVhZGluZ0RhdGUS'
    'MAoTZmluaXNoZWRSZWFkaW5nRGF0ZRgLIAEoA1ITZmluaXNoZWRSZWFkaW5nRGF0ZRIYCgdwcm'
    'l2YXRlGAwgASgIUgdwcml2YXRlEhgKB21lZGlhSWQYZCABKANSB21lZGlhSWQ=');

@$core.Deprecated('Use backupHistoryDescriptor instead')
const BackupHistory$json = {
  '1': 'BackupHistory',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
    {'1': 'lastRead', '3': 2, '4': 1, '5': 3, '10': 'lastRead'},
    {'1': 'readDuration', '3': 3, '4': 1, '5': 3, '10': 'readDuration'},
  ],
};

/// Descriptor for `BackupHistory`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupHistoryDescriptor = $convert.base64Decode(
    'Cg1CYWNrdXBIaXN0b3J5EhAKA3VybBgBIAEoCVIDdXJsEhoKCGxhc3RSZWFkGAIgASgDUghsYX'
    'N0UmVhZBIiCgxyZWFkRHVyYXRpb24YAyABKANSDHJlYWREdXJhdGlvbg==');

@$core.Deprecated('Use backupSourceDescriptor instead')
const BackupSource$json = {
  '1': 'BackupSource',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'sourceId', '3': 2, '4': 1, '5': 3, '10': 'sourceId'},
  ],
};

/// Descriptor for `BackupSource`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupSourceDescriptor = $convert.base64Decode(
    'CgxCYWNrdXBTb3VyY2USEgoEbmFtZRgBIAEoCVIEbmFtZRIaCghzb3VyY2VJZBgCIAEoA1IIc2'
    '91cmNlSWQ=');

@$core.Deprecated('Use backupPreferenceDescriptor instead')
const BackupPreference$json = {
  '1': 'BackupPreference',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.mihon.PreferenceValue',
      '10': 'value'
    },
  ],
};

/// Descriptor for `BackupPreference`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupPreferenceDescriptor = $convert.base64Decode(
    'ChBCYWNrdXBQcmVmZXJlbmNlEhAKA2tleRgBIAEoCVIDa2V5EiwKBXZhbHVlGAIgASgLMhYubW'
    'lob24uUHJlZmVyZW5jZVZhbHVlUgV2YWx1ZQ==');

@$core.Deprecated('Use preferenceValueDescriptor instead')
const PreferenceValue$json = {
  '1': 'PreferenceValue',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'value', '3': 2, '4': 1, '5': 12, '10': 'value'},
  ],
};

/// Descriptor for `PreferenceValue`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List preferenceValueDescriptor = $convert.base64Decode(
    'Cg9QcmVmZXJlbmNlVmFsdWUSEgoEdHlwZRgBIAEoCVIEdHlwZRIUCgV2YWx1ZRgCIAEoDFIFdm'
    'FsdWU=');

@$core.Deprecated('Use backupSourcePreferencesDescriptor instead')
const BackupSourcePreferences$json = {
  '1': 'BackupSourcePreferences',
  '2': [
    {'1': 'sourceKey', '3': 1, '4': 1, '5': 9, '10': 'sourceKey'},
    {
      '1': 'prefs',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.mihon.BackupPreference',
      '10': 'prefs'
    },
  ],
};

/// Descriptor for `BackupSourcePreferences`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupSourcePreferencesDescriptor =
    $convert.base64Decode(
        'ChdCYWNrdXBTb3VyY2VQcmVmZXJlbmNlcxIcCglzb3VyY2VLZXkYASABKAlSCXNvdXJjZUtleR'
        'ItCgVwcmVmcxgCIAMoCzIXLm1paG9uLkJhY2t1cFByZWZlcmVuY2VSBXByZWZz');

@$core.Deprecated('Use backupExtensionStoreDescriptor instead')
const BackupExtensionStore$json = {
  '1': 'BackupExtensionStore',
  '2': [
    {'1': 'indexUrl', '3': 1, '4': 1, '5': 9, '10': 'indexUrl'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'badgeLabel',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'badgeLabel',
      '17': true
    },
    {'1': 'contactWebsite', '3': 4, '4': 1, '5': 9, '10': 'contactWebsite'},
    {'1': 'signingKey', '3': 5, '4': 1, '5': 9, '10': 'signingKey'},
    {
      '1': 'contactDiscord',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'contactDiscord',
      '17': true
    },
    {
      '1': 'isLegacy',
      '3': 7,
      '4': 1,
      '5': 8,
      '9': 2,
      '10': 'isLegacy',
      '17': true
    },
    {
      '1': 'extensionListUrl',
      '3': 8,
      '4': 1,
      '5': 9,
      '9': 3,
      '10': 'extensionListUrl',
      '17': true
    },
  ],
  '8': [
    {'1': '_badgeLabel'},
    {'1': '_contactDiscord'},
    {'1': '_isLegacy'},
    {'1': '_extensionListUrl'},
  ],
};

/// Descriptor for `BackupExtensionStore`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupExtensionStoreDescriptor = $convert.base64Decode(
    'ChRCYWNrdXBFeHRlbnNpb25TdG9yZRIaCghpbmRleFVybBgBIAEoCVIIaW5kZXhVcmwSEgoEbm'
    'FtZRgCIAEoCVIEbmFtZRIjCgpiYWRnZUxhYmVsGAMgASgJSABSCmJhZGdlTGFiZWyIAQESJgoO'
    'Y29udGFjdFdlYnNpdGUYBCABKAlSDmNvbnRhY3RXZWJzaXRlEh4KCnNpZ25pbmdLZXkYBSABKA'
    'lSCnNpZ25pbmdLZXkSKwoOY29udGFjdERpc2NvcmQYBiABKAlIAVIOY29udGFjdERpc2NvcmSI'
    'AQESHwoIaXNMZWdhY3kYByABKAhIAlIIaXNMZWdhY3mIAQESLwoQZXh0ZW5zaW9uTGlzdFVybB'
    'gIIAEoCUgDUhBleHRlbnNpb25MaXN0VXJsiAEBQg0KC19iYWRnZUxhYmVsQhEKD19jb250YWN0'
    'RGlzY29yZEILCglfaXNMZWdhY3lCEwoRX2V4dGVuc2lvbkxpc3RVcmw=');
