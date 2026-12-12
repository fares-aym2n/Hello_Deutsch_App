import 'package:flutter/material.dart';
import 'package:german_app/Widget/app_theme.dart';
import 'package:german_app/screen/Hom_page.dart';
import 'package:german_app/screen/favorites_page.dart';
import 'package:german_app/state/app_scope.dart';

/// Root authenticated shell providing persistent bottom navigation between
/// [Home_pages] and [FavoritesPage].
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;
  bool _initializedData = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedData) return;
    _initializedData = true;
    final scope = AppScope.of(context);
    scope.favoritesController.loadFavorites();
    if (scope.quoteController.quote == null &&
        !scope.quoteController.isLoading) {
      scope.quoteController.fetchQuote();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          Home_pages(),
          FavoritesPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: AppColors.appBar,
        selectedItemColor: Colors.white,
        unselectedItemColor: AppColors.card,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
