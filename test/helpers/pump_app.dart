import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/l10n/l10n.dart';
import 'package:loom_group/core/theme/app_theme.dart';

extension PumpApp on WidgetTester {
  /// Pumps [child] inside a themed, localized [MaterialApp] and [Scaffold].
  Future<void> pumpApp(Widget child, {double textScale = 1}) {
    return pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: Scaffold(body: child),
      ),
    );
  }

  /// Pumps [slivers] inside a [CustomScrollView].
  Future<void> pumpSlivers(List<Widget> slivers, {double textScale = 1}) =>
      pumpApp(CustomScrollView(slivers: slivers), textScale: textScale);

  /// Sets the logical screen size for the rest of the test.
  void setScreenSize(Size size) {
    view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(view.reset);
  }
}

/// English strings, for asserting on text without a widget tree.
final AppLocalizations testL10n = lookupAppLocalizations(const Locale('en'));
