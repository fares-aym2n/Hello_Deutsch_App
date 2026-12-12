import 'package:flutter/material.dart';
import 'package:german_app/models/favorite_item.dart';
import 'package:german_app/screen/Colors.dart';
import 'package:german_app/screen/Family_members.dart';
import 'package:german_app/screen/Hom_page.dart';
import 'package:german_app/screen/Numbers.dart';
import 'package:german_app/screen/Phrases.dart';
import 'package:german_app/screen/favorites_page.dart';
import 'package:german_app/screen/item_details_page.dart';
import 'package:german_app/screen/main_navigation_page.dart';
import 'package:german_app/screen/sign_in_page.dart';
import 'package:german_app/screen/sign_up_page.dart';
import 'package:german_app/screen/splash_screen.dart';

/// Centralized route names for the entire application.
abstract class AppRoutes {
  static const String splash = '/splash';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String main = '/main';
  static const String home = '/home';
  static const String favorites = '/favorites';
  static const String numbers = '/numbers';
  static const String familyMembers = '/family-members';
  static const String colors = '/colors';
  static const String phrases = '/phrases';
  static const String itemDetails = '/item-details';
}

/// Typed arguments required when navigating to [AppRoutes.itemDetails].
class ItemDetailsArgs {
  final FavoriteItem item;
  final String heroTag;

  const ItemDetailsArgs({
    required this.item,
    required this.heroTag,
  });
}

/// Centralized route registry and generator configured on [MaterialApp].
abstract class AppRouter {
  static Map<String, WidgetBuilder> get routes => {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.signIn: (_) => const SignInPage(),
        AppRoutes.signUp: (_) => const SignUpPage(),
        AppRoutes.main: (_) => const MainNavigationPage(),
        AppRoutes.home: (_) => const Home_pages(),
        AppRoutes.favorites: (_) => const FavoritesPage(),
        AppRoutes.numbers: (_) => NumbersPage(),
        AppRoutes.familyMembers: (_) => FamilyMembersPage(),
        AppRoutes.colors: (_) => ColorPage(),
        AppRoutes.phrases: (_) => PhrasesPage(),
      };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == AppRoutes.itemDetails) {
      final args = settings.arguments;
      if (args is ItemDetailsArgs) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ItemDetailsPage(
            item: args.item,
            heroTag: args.heroTag,
          ),
        );
      }
      assert(
        false,
        'AppRoutes.itemDetails requires an ItemDetailsArgs argument.',
      );
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const MainNavigationPage(),
      );
    }

    final builder = routes[settings.name];
    if (builder != null) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: builder,
      );
    }

    return null;
  }
}
