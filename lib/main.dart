import 'package:flutter/material.dart';
import 'package:german_app/repositories/auth_repository.dart';
import 'package:german_app/repositories/favorites_repository.dart';
import 'package:german_app/repositories/quote_repository.dart';
import 'package:german_app/routes/app_routes.dart';
import 'package:german_app/services/auth_service.dart';
import 'package:german_app/services/local_storage_service.dart';
import 'package:german_app/services/quote_api_service.dart';
import 'package:german_app/state/app_scope.dart';
import 'package:german_app/state/auth_controller.dart';
import 'package:german_app/state/favorites_controller.dart';
import 'package:german_app/state/quote_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GermanLearn());
}

class GermanLearn extends StatefulWidget {
  final AuthController? authController;
  final FavoritesController? favoritesController;
  final QuoteController? quoteController;
  final Widget? home;

  const GermanLearn({
    super.key,
    this.authController,
    this.favoritesController,
    this.quoteController,
    this.home,
  });

  @override
  State<GermanLearn> createState() => _GermanLearnState();
}

class _GermanLearnState extends State<GermanLearn> {
  late final AuthController _authController;
  late final FavoritesController _favoritesController;
  late final QuoteController _quoteController;

  late final bool _ownsAuth;
  late final bool _ownsFavorites;
  late final bool _ownsQuote;

  @override
  void initState() {
    super.initState();
    final storage = LocalStorageService();

    _ownsAuth = widget.authController == null;
    _authController = widget.authController ??
        AuthController(AuthRepository(LocalAuthService(storage)));

    _ownsFavorites = widget.favoritesController == null;
    _favoritesController = widget.favoritesController ??
        FavoritesController(FavoritesRepository(storage));

    _ownsQuote = widget.quoteController == null;
    _quoteController = widget.quoteController ??
        QuoteController(QuoteRepository(QuoteApiService()));
  }

  @override
  void dispose() {
    if (_ownsAuth) _authController.dispose();
    if (_ownsFavorites) _favoritesController.dispose();
    if (_ownsQuote) _quoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      authController: _authController,
      favoritesController: _favoritesController,
      quoteController: _quoteController,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: widget.home == null ? AppRoutes.splash : null,
        home: widget.home,
        routes: AppRouter.routes,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
