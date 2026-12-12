import 'package:flutter/material.dart';
import 'package:german_app/Widget/app_theme.dart';
import 'package:german_app/routes/app_routes.dart';
import 'package:german_app/state/app_scope.dart';

/// Initial splash screen that displays branding and routes the user based on
/// persisted authentication state.
class SplashScreen extends StatefulWidget {
  final Duration splashDelay;

  const SplashScreen({
    super.key,
    this.splashDelay = const Duration(milliseconds: 1500),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _startedNavigation = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_startedNavigation) return;
    _startedNavigation = true;
    _bootstrapAndNavigate();
  }

  Future<void> _bootstrapAndNavigate() async {
    final scope = AppScope.of(context);
    await Future.wait([
      scope.authController.initialize(),
      scope.favoritesController.loadFavorites(),
      Future<void>.delayed(widget.splashDelay),
    ]);

    if (!mounted) return;
    final routeName = scope.authController.isAuthenticated
        ? AppRoutes.main
        : AppRoutes.signIn;

    Navigator.of(context).pushReplacementNamed(routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/images/german_app_icon.png',
                width: 130,
                height: 130,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Hallo Deutsch',
              style: TextStyle(
                fontFamily: 'Pacifico',
                fontSize: 38,
                color: AppColors.appBar,
              ),
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.appBar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
