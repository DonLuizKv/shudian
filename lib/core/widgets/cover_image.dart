import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';

/// The cached thumbnail of a cover, by its hash. Null without thumbnail;
/// a missing file falls back to the composed cover in [BookCover].
final coverImageProvider = Provider.family<ImageProvider?, String?>((
  ref,
  thumb,
) {
  if (thumb == null) return null;
  final dir = ref.watch(dataDirProvider);
  return FileImage(File('${dir.path}/thumbs/$thumb.webp'));
});
