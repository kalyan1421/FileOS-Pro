import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Active theme mode. Light is the primary theme (Design System v2).
/// Toggled from the app shell; persistence can be layered on later.
final themeModeProvider =
    StateProvider<ThemeMode>((ref) => ThemeMode.light);
