import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_app/Widget/Category.dart';
import 'package:german_app/Widget/List_Item.dart';
import 'package:german_app/Widget/Phrases_Item.dart';
import 'package:german_app/Widget/quote_card.dart';
import 'package:german_app/main.dart';
import 'package:german_app/models/number.dart';
import 'package:german_app/models/phrases.dart';
import 'package:german_app/repositories/auth_repository.dart';
import 'package:german_app/repositories/favorites_repository.dart';
import 'package:german_app/repositories/quote_repository.dart';
import 'package:german_app/routes/app_routes.dart';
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
import 'package:german_app/services/auth_service.dart';
import 'package:german_app/services/local_storage_service.dart';
import 'package:german_app/services/quote_api_service.dart';
import 'package:german_app/state/auth_controller.dart';
import 'package:german_app/state/favorites_controller.dart';
import 'package:german_app/state/quote_controller.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({
    AuthController auth,
    FavoritesController favorites,
    QuoteController quote,
  })> buildControllers({
    Map<String, Object> initialPrefs = const {},
    http.Client? httpClient,
  }) async {
    SharedPreferences.setMockInitialValues(initialPrefs);
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorageService(preferences: prefs);
    final client = httpClient ??
        MockClient((_) async {
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'quote': 'Übung macht den Meister.',
              'authorName': 'Sprichwort',
            })),
            200,
          );
        });

    return (
      auth: AuthController(AuthRepository(LocalAuthService(storage))),
      favorites: FavoritesController(FavoritesRepository(storage)),
      quote: QuoteController(QuoteRepository(QuoteApiService(client: client))),
    );
  }

  group('Splash & Authentication flow', () {
    testWidgets('Splash navigates to SignInPage when unauthenticated',
        (tester) async {
      final c = await buildControllers();
      await tester.pumpWidget(
        GermanLearn(
          authController: c.auth,
          favoritesController: c.favorites,
          quoteController: c.quote,
          home: const SplashScreen(splashDelay: Duration(milliseconds: 50)),
        ),
      );

      expect(find.byType(SplashScreen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.byType(SignInPage), findsOneWidget);
    });

    testWidgets('Splash navigates to MainNavigationPage when session exists',
        (tester) async {
      final c = await buildControllers(
        initialPrefs: {
          'auth_current_user_v1': jsonEncode({
            'id': '1',
            'name': 'Fares',
            'email': 'fares@example.com',
          }),
        },
      );

      await tester.pumpWidget(
        GermanLearn(
          authController: c.auth,
          favoritesController: c.favorites,
          quoteController: c.quote,
          home: const SplashScreen(splashDelay: Duration(milliseconds: 50)),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.byType(MainNavigationPage), findsOneWidget);
      expect(find.byType(Home_pages), findsOneWidget);
    });

    testWidgets('Sign Up validates inputs, creates account, and signs in',
        (tester) async {
      final c = await buildControllers();

      await tester.pumpWidget(
        GermanLearn(
          authController: c.auth,
          favoritesController: c.favorites,
          quoteController: c.quote,
          home: const SignInPage(),
        ),
      );

      // Navigate to Sign Up page
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(find.byType(SignUpPage), findsOneWidget);

      // Submit empty form -> validation errors
      final signUpButton = find.widgetWithText(ElevatedButton, 'Sign Up');
      await tester.ensureVisible(signUpButton);
      await tester.tap(signUpButton);
      await tester.pump();
      expect(find.text('Please enter your name.'), findsOneWidget);

      // Fill valid sign up data
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Anna');
      await tester.enterText(fields.at(1), 'anna@example.com');
      await tester.enterText(fields.at(2), 'secret123');
      await tester.enterText(fields.at(3), 'secret123');

      await tester.ensureVisible(signUpButton);
      await tester.tap(signUpButton);
      await tester.pumpAndSettle();

      expect(find.byType(MainNavigationPage), findsOneWidget);
      expect(c.auth.isAuthenticated, isTrue);

      // Sign out and sign back in
      await tester.tap(find.byIcon(Icons.logout));
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);

      final signInFields = find.byType(TextFormField);
      await tester.enterText(signInFields.at(0), 'anna@example.com');
      await tester.enterText(signInFields.at(1), 'secret123');
      final signInButton = find.widgetWithText(ElevatedButton, 'Sign In');
      await tester.ensureVisible(signInButton);
      await tester.tap(signInButton);
      await tester.pumpAndSettle();

      expect(find.byType(MainNavigationPage), findsOneWidget);
    });
  });

  group('Favorites & Persistence & BottomNavigationBar', () {
    testWidgets(
        'Toggling favorite shows SnackBar, prevents duplicates, persists, and syncs with FavoritesPage',
        (tester) async {
      final c = await buildControllers();

      await tester.pumpWidget(
        GermanLearn(
          authController: c.auth,
          favoritesController: c.favorites,
          quoteController: c.quote,
          home: const MainNavigationPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Favorites tab -> empty state
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.byType(FavoritesPage), findsOneWidget);
      expect(find.text('No favorites yet'), findsOneWidget);

      // Switch back to Home tab, open Numbers category
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Numbers'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.byType(NumbersPage), findsOneWidget);

      // Tap heart icon on first item ("Eins")
      await tester.tap(find.byIcon(Icons.favorite_border).first);
      await tester.pump();
      expect(find.text('Added "Eins" to Favorites'), findsOneWidget);

      // Verify persistence in a fresh FavoritesController backed by same prefs
      final prefs = await SharedPreferences.getInstance();
      final reloaded = FavoritesController(
        FavoritesRepository(LocalStorageService(preferences: prefs)),
      );
      await reloaded.loadFavorites();
      expect(reloaded.favorites.length, 1);
      expect(reloaded.favorites.first.germanName, 'Eins');

      // Ensure duplicates are not created
      await c.favorites.toggleFavorite(reloaded.favorites.first);
      expect(c.favorites.favorites.length, 0);
      await c.favorites.toggleFavorite(reloaded.favorites.first);
      expect(c.favorites.favorites.length, 1);

      // Go back to MainNavigationPage -> Favorites tab shows "Eins"
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('Eins'), findsOneWidget);

      // Remove directly from FavoritesPage
      await tester.tap(find.byIcon(Icons.favorite).first);
      await tester.pumpAndSettle();
      expect(find.text('Removed "Eins" from Favorites'), findsOneWidget);
      expect(find.text('No favorites yet'), findsOneWidget);
    });
  });

  group('German Quote API & Error Fallback', () {
    test('QuoteApiService decodes UTF-8 German quote response', () async {
      final mockClient = MockClient((_) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'quote':
                'Wüchsen die Kinder fort, wie sie sich andeuten, wir hätten lauter Genies.',
            'authorName': 'Johann Wolfgang von Goethe',
          })),
          200,
        );
      });

      final service = QuoteApiService(client: mockClient);
      final quote = await service.fetchRandomGermanQuote();

      expect(quote.text, contains('Wüchsen'));
      expect(quote.author, 'Johann Wolfgang von Goethe');
      expect(quote.isFallback, isFalse);
    });

    testWidgets('QuoteCard shows error message when API fails',
        (tester) async {
      final failingClient = MockClient((_) async {
        return http.Response('Server Error', 500);
      });
      final c = await buildControllers(httpClient: failingClient);

      await tester.pumpWidget(
        GermanLearn(
          authController: c.auth,
          favoritesController: c.favorites,
          quoteController: c.quote,
          home: const Scaffold(body: QuoteCard()),
        ),
      );

      await c.quote.fetchQuote();
      await tester.pump();

      expect(find.text('No internet connection.'), findsOneWidget);
      expect(c.quote.quote, isNull);
      expect(c.quote.errorMessage, 'No internet connection.');
    });
  });

  group('Animations & Hero transitions', () {
    testWidgets('Category animates with AnimatedContainer on tap',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Category(
              text: 'Numbers',
              color: const Color(0xFFA7A78D),
              OnTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.byType(AnimatedContainer), findsOneWidget);
      await tester.tap(find.text('Numbers'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(tapped, isTrue);
    });

    testWidgets('NumbersPage uses AnimatedOpacity for fade-in', (tester) async {
      final c = await buildControllers();
      await tester.pumpWidget(
        GermanLearn(
          authController: c.auth,
          favoritesController: c.favorites,
          quoteController: c.quote,
          home: NumbersPage(),
        ),
      );

      final before = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
      expect(before.opacity, 0.0);

      await tester.pump();
      final after = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
      expect(after.opacity, 1.0);
    });

    testWidgets(
        'Tapping List_Item and PhraseItem navigates to ItemDetailsPage with matching Hero tag',
        (tester) async {
      final c = await buildControllers();
      final number = Number(
        Image: 'assets/images/numbers/number_one.png',
        Gm_name: 'Eins',
        En_name: 'One',
        Sound: 'sounds/numbers/Eins.m4a',
      );
      final phrase = Phrase(
        Gm_name: 'Guten Morgen',
        En_name: 'Good Morning',
        Sound: 'sounds/phrases/Good moring.m4a',
      );

      await tester.pumpWidget(
        GermanLearn(
          authController: c.auth,
          favoritesController: c.favorites,
          quoteController: c.quote,
          home: Scaffold(
            body: Column(
              children: [
                List_Item(number: number),
                PhraseItem(phrase: phrase),
              ],
            ),
          ),
        ),
      );

      final sourceHero = tester.widget<Hero>(find.byType(Hero).first);
      await tester.tap(find.text('Eins'));
      await tester.pumpAndSettle();

      expect(find.byType(ItemDetailsPage), findsOneWidget);
      final destHero = tester.widget<Hero>(find.byType(Hero));
      expect(destHero.tag, sourceHero.tag);

      // Navigate back and verify PhraseItem Hero navigation
      await tester.pageBack();
      await tester.pumpAndSettle();

      final phraseSourceHero = tester.widget<Hero>(find.byType(Hero).last);
      await tester.tap(find.text('Guten Morgen'));
      await tester.pumpAndSettle();

      expect(find.byType(ItemDetailsPage), findsOneWidget);
      final phraseDestHero = tester.widget<Hero>(find.byType(Hero));
      expect(phraseDestHero.tag, phraseSourceHero.tag);
    });
  });

  group('Named Routes', () {
    test('All AppRoutes constants are unique', () {
      const names = [
        AppRoutes.splash,
        AppRoutes.signIn,
        AppRoutes.signUp,
        AppRoutes.main,
        AppRoutes.home,
        AppRoutes.favorites,
        AppRoutes.numbers,
        AppRoutes.familyMembers,
        AppRoutes.colors,
        AppRoutes.phrases,
        AppRoutes.itemDetails,
      ];
      expect(names.toSet().length, names.length);
    });

    testWidgets('GermanLearn uses initialRoute and navigates across all category named routes',
        (tester) async {
      final c = await buildControllers();

      await tester.pumpWidget(
        GermanLearn(
          authController: c.auth,
          favoritesController: c.favorites,
          quoteController: c.quote,
        ),
      );

      expect(find.byType(SplashScreen), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);

      // Boot MainNavigationPage to verify all 4 category named routes & back nav
      await tester.pumpWidget(
        GermanLearn(
          key: UniqueKey(),
          authController: c.auth,
          favoritesController: c.favorites,
          quoteController: c.quote,
          home: const MainNavigationPage(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Family Members'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyMembersPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Colors'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.byType(ColorPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Phrases'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.byType(PhrasesPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(Home_pages), findsOneWidget);
    });
  });
}
