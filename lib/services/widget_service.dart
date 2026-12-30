import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_date.dart';

/// The slice of a hobby the home-screen widgets need.
class WidgetHobby {
  const WidgetHobby({
    required this.id,
    required this.name,
    required this.doneKeys,
  });

  final int id;
  final String name;
  final Set<String> doneKeys;
}

enum HomeWidgetKind { month, overview }

/// Pushes a compact snapshot (hobbies, completions and the active theme
/// colours) to the native Android widgets, and asks the launcher to pin them.
///
/// The native side draws the calendars itself, so the widgets keep working
/// and stay current without the Flutter engine running.
class WidgetService {
  WidgetService({MethodChannel? channel})
    : _channel =
          channel ??
          const MethodChannel('com.workwithafridi.trackmyhobby/widgets');

  /// How far back completions are sent. Widgets only draw the current month
  /// and a short recent strip, so this leaves room for month rollovers while
  /// the app is closed.
  static const historyDays = 400;

  final MethodChannel _channel;
  Timer? _debounce;

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Coalesces bursts of changes (e.g. toggling several days) into one push.
  void scheduleSync(String payload) {
    if (!isSupported) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        await _channel.invokeMethod<void>('sync', payload);
      } on PlatformException catch (error) {
        debugPrint('Widget sync failed: ${error.message}');
      } on MissingPluginException {
        // Not running inside the Android host (e.g. widget tests).
      }
    });
  }

  /// Returns false when the launcher cannot pin widgets directly.
  Future<bool> requestPin(HomeWidgetKind kind) async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('pin', kind.name) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Map<String, int> _tokens(ColorScheme scheme) => {
    'paper': scheme.surface.toARGB32(),
    'ink': scheme.primary.toARGB32(),
    'accent': scheme.secondary.toARGB32(),
    'muted': scheme.onSurfaceVariant.toARGB32(),
    'rule': scheme.surfaceContainerHighest.toARGB32(),
    'card': scheme.surfaceContainerLow.toARGB32(),
  };

  /// Builds the JSON the native widgets read. Colours come straight from the
  /// app's own [ColorScheme]s so widgets always match the selected palette.
  static String buildPayload({
    required ColorScheme light,
    required ColorScheme dark,
    required ThemeMode themeMode,
    required Iterable<WidgetHobby> hobbies,
    DateTime? now,
  }) {
    final today = AppDate.dateOnly(now ?? DateTime.now());
    final earliest = AppDate.storageKey(
      today.subtract(const Duration(days: historyDays)),
    );
    return jsonEncode({
      'version': 1,
      'themeMode': themeMode.name,
      'colors': {'light': _tokens(light), 'dark': _tokens(dark)},
      'hobbies': [
        for (final hobby in hobbies)
          {
            'id': hobby.id,
            'name': hobby.name,
            'done':
                (hobby.doneKeys
                    .where((k) => k.compareTo(earliest) >= 0)
                    .toList()
                  ..sort()),
          },
      ],
    });
  }
}
