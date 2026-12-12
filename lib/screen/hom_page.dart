import 'package:flutter/material.dart';
import 'package:german_app/Widget/category.dart';
import 'package:german_app/Widget/quote_card.dart';
import 'package:german_app/routes/app_routes.dart';
import 'package:german_app/state/app_scope.dart';

class Home_pages extends StatelessWidget {
  const Home_pages({super.key});

  Future<void> _signOut(BuildContext context) async {
    final authController = AppScope.maybeOf(context)?.authController;
    if (authController == null) return;
    await authController.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.signIn,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffef6db),
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: const Color.fromARGB(255, 70, 74, 70),
        centerTitle: true,
        title: const Text(
          "Hallo Deutsch",
          style: TextStyle(
              fontFamily: 'Pacifico', fontSize: 35, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            const SizedBox(
              height: 14,
            ),
            ClipRRect(
              child: Category(
                OnTap: () {
                  Navigator.pushNamed(context, AppRoutes.numbers);
                },
                text: 'Numbers',
                color: const Color(0xFFA7A78D),
              ),
            ),
            const SizedBox(
              height: 14,
            ),
            Category(
              OnTap: () {
                Navigator.pushNamed(context, AppRoutes.familyMembers);
              },
              text: 'Family Members',
              color: const Color(0xFFA7A78D),
            ),
            const SizedBox(
              height: 14,
            ),
            Category(
              OnTap: () {
                Navigator.pushNamed(context, AppRoutes.colors);
              },
              text: 'Colors',
              color: const Color(0xFFA7A78D),
            ),
            const SizedBox(
              height: 14,
            ),
            Category(
              OnTap: () {
                Navigator.pushNamed(context, AppRoutes.phrases);
              },
              text: 'Phrases',
              color: const Color(0xFFA7A78D),
            ),
            const SizedBox(
              height: 16,
            ),
            const QuoteCard(),
          ],
        ),
      ),
    );
  }
}
