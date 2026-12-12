import 'package:flutter/material.dart';
import 'package:german_app/state/auth_controller.dart';
import 'package:german_app/state/favorites_controller.dart';
import 'package:german_app/state/quote_controller.dart';

/// Exposes application-level state controllers down the widget tree without
/// coupling UI widgets to storage or HTTP services.
class AppScope extends InheritedWidget {
  final AuthController authController;
  final FavoritesController favoritesController;
  final QuoteController quoteController;

  const AppScope({
    super.key,
    required this.authController,
    required this.favoritesController,
    required this.quoteController,
    required super.child,
  });

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in context.');
    return scope!;
  }

  static AppScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppScope>();
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return authController != oldWidget.authController ||
        favoritesController != oldWidget.favoritesController ||
        quoteController != oldWidget.quoteController;
  }
}
