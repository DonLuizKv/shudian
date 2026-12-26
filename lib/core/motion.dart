import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';

/// Every animation of the app lasts less than 400 ms.
const bookOpenDuration = Duration(milliseconds: 340);
const shortDuration = Duration(milliseconds: 180);

/// Whether to animate: off in Ajustes or when Android asks to remove
/// animations, everything is instant.
bool animationsOn(BuildContext context, WidgetRef ref) =>
    ref.watch(settingsProvider.select((s) => s.animations)) &&
    !MediaQuery.disableAnimationsOf(context);

/// [duration], or zero when animations are off.
Duration motion(BuildContext context, WidgetRef ref, Duration duration) =>
    animationsOn(context, ref) ? duration : Duration.zero;
