// Tests de l'application "Famille Wesley".
//
// NOTE : on ne peut pas pumper `WesleyApp` tel quel, car `WebViewScreen`
// instancie une vraie `InAppWebView` qui exige une implémentation de
// plateforme (absente dans l'environnement de test) et fait échouer le test.
// On teste donc ici ce qui est indépendant de la WebView : le thème/branding
// et l'écran de politique de confidentialité.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:famille_wesley/main.dart';
import 'package:famille_wesley/privacy_policy_screen.dart';

void main() {
  group('Thème et branding', () {
    testWidgets('WesleyApp expose un MaterialApp sans bandeau debug', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const WesleyApp(home: PrivacyPolicyScreen()));

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    });

    testWidgets('La configuration du thème est correcte', (
      WidgetTester tester,
    ) async {
      // `home` substitué : on ne monte pas la WebView en environnement de test.
      await tester.pumpWidget(const WesleyApp(home: SizedBox()));

      final MaterialApp app = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );
      expect(app.debugShowCheckedModeBanner, isFalse);
      expect(app.title, 'Famille Wesley');
      expect(app.theme?.useMaterial3, isTrue);
      expect(app.theme?.colorScheme.primary, const Color(0xFFb45309));
    });
  });

  group('PrivacyPolicyScreen', () {
    Future<void> pumpScreen(WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyScreen()));
    }

    testWidgets('affiche le titre et la dernière mise à jour', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text('Politique de confidentialité'), findsOneWidget);
      expect(find.textContaining('Dernière mise à jour'), findsOneWidget);
    });

    testWidgets('déroule les 9 sections de la politique', (
      WidgetTester tester,
    ) async {
      await pumpScreen(tester);

      for (var i = 1; i <= 9; i++) {
        expect(
          find.textContaining('$i.'),
          findsWidgets,
          reason: 'La section $i devrait être présente',
        );
      }
    });

    testWidgets('mentionne le site hébergeur', (WidgetTester tester) async {
      await pumpScreen(tester);

      // Fait défiler jusqu'au pied de page pour vérifier son rendu.
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('heritage-wesley.netlify.app'), findsWidgets);
    });

    testWidgets('le bouton retour revient à l\'écran précédent', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                ),
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('ouvrir'));
      await tester.pumpAndSettle();
      expect(find.byType(PrivacyPolicyScreen), findsOneWidget);

      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();
      expect(find.byType(PrivacyPolicyScreen), findsNothing);
    });
  });
}
