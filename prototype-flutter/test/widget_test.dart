import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citeconnect/data/mock_data.dart';
import 'package:citeconnect/screens/auth/login_screen.dart';
import 'package:citeconnect/screens/auth/signup_screen.dart';
import 'package:citeconnect/screens/auth/welcome_screen.dart';
import 'package:citeconnect/main.dart';
import 'package:citeconnect/state/auth_controller.dart';
import 'package:citeconnect/widgets/sheet_scaffold.dart';

/// Onglet Mon Compte → profil public (première page).
Future<void> openProfile(WidgetTester tester) async {
  await tester.tap(find.text('Mon Compte'));
  await tester.pumpAndSettle();
}

/// Profil public → « Informations sur la personne » → Mon Compte privé.
Future<void> openInfo(WidgetTester tester) async {
  await openProfile(tester);
  await tester.tap(find.text('Informations sur la personne'));
  await tester.pumpAndSettle();
}

/// Champ i du bottom sheet ouvert (isolé des champs de la page derrière).
Finder sheetField(int i) => find
    .descendant(
        of: find.byType(SheetScaffold), matching: find.byType(TextField))
    .at(i);

/// Libellé exact dans le bottom sheet ouvert (évite les homonymes derrière).
Finder sheetText(String s) =>
    find.descendant(of: find.byType(SheetScaffold), matching: find.text(s));

/// Écran de test haut et large : tout le contenu des pages tient dans la
/// zone visible, les listes paresseuses construisent leurs éléments.
void useTallScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(1000, 2200);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

/// Amène [f] dans la zone visible de son ancêtre scrollable, puis le touche.
Future<void> tapVisible(WidgetTester tester, Finder f,
    {bool settleFirst = true, bool settleAfter = true}) async {
  await tester.ensureVisible(f);
  if (settleFirst) await tester.pumpAndSettle();
  await tester.tap(f);
  if (settleAfter) await tester.pumpAndSettle();
}

/// Idem pour la saisie d'un champ.
Future<void> typeVisible(WidgetTester tester, Finder f, String text) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.enterText(f, text);
  await tester.pumpAndSettle();
}

/// Finder limité à l'écran d'accès encore empilé sous le précédent.
Finder inWelcome(Finder f) =>
    find.descendant(of: find.byType(WelcomeScreen), matching: f);
Finder inLogin(Finder f) =>
    find.descendant(of: find.byType(LoginScreen), matching: f);
Finder inSignup(Finder f) =>
    find.descendant(of: find.byType(SignupScreen), matching: f);

/// Fait défiler la liste principale jusqu'à [label].
Future<void> scrollTo(WidgetTester tester, String label,
    {double delta = 300}) async {
  await tester.scrollUntilVisible(
    find.text(label),
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

/// Mot de passe de fixture : les tests le définissent eux-mêmes. Ils ne dépendent
/// donc d'aucune valeur compilée (--dart-define) ni d'aucun secret du dépôt.
const String _demoFixture = 'Maquette2026!';

void main() {
  test('La connexion est limitée après cinq échecs puis se débloque', () async {
    var now = DateTime(2026, 11, 25, 12);
    final AuthController auth =
        AuthController(clock: () => now, demoPassword: _demoFixture);

    for (var i = 0; i < 5; i++) {
      expect(
        await auth.signIn(
            email: AuthController.demoEmail, password: 'incorrect'),
        isFalse,
      );
    }
    expect(auth.error, contains('Trop de tentatives'));
    expect(
      await auth.signIn(
          email: AuthController.demoEmail,
          password: _demoFixture),
      isFalse,
    );

    now = now.add(const Duration(seconds: 31));
    expect(
      await auth.signIn(
          email: AuthController.demoEmail,
          password: _demoFixture),
      isTrue,
    );
    auth.dispose();
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('E-mail, pseudo et nouveau mot de passe remplacent les identifiants',
      () async {
    final AuthController auth = AuthController(
      demoPassword: _demoFixture,
      session: const AuthUser(
        name: 'Léo Martin',
        email: AuthController.demoEmail,
        method: AuthMethod.email,
      ),
    );

    expect(auth.updateUsername('@Camille.Test'), isTrue);
    expect(auth.user?.username, 'camille.test');
    expect(auth.updateUsername('a'), isFalse);
    expect(auth.updateEmail('camille@exemple.fr'), isTrue);
    auth.signOut();

    expect(
      await auth.signIn(
          email: AuthController.demoEmail,
          password: _demoFixture),
      isFalse,
    );
    expect(
      await auth.signIn(
          email: 'camille@exemple.fr', password: _demoFixture),
      isTrue,
    );
    expect(auth.user?.username, 'camille.test');
    expect(
      await auth.changePassword(
          currentPassword: 'incorrect', newPassword: 'Nouveau123!'),
      isFalse,
    );
    expect(
      await auth.changePassword(
          currentPassword: _demoFixture,
          newPassword: 'Nouveau123!'),
      isTrue,
    );
    auth.signOut();

    expect(
      await auth.signIn(
          email: 'camille@exemple.fr', password: _demoFixture),
      isFalse,
    );
    expect(
      await auth.signIn(email: 'camille@exemple.fr', password: 'Nouveau123!'),
      isTrue,
    );
    auth.dispose();
  }, timeout: const Timeout(Duration(seconds: 60)));

  testWidgets('Mon Compte affiche le profil, les infos et les deux pièces',
      (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    expect(find.text('Mon Compte'), findsNWidgets(2));
    expect(find.text('Léo, 31 ans'), findsOneWidget);
    expect(find.text('31 ans'), findsOneWidget);
    await tester.scrollUntilVisible(
        find.text('42 Rue de la Mairie, 75001 Paris'), 300);
    await tester.pumpAndSettle();
    expect(find.text('42 Rue de la Mairie, 75001 Paris'), findsOneWidget);

    // La section documents est sous la ligne de flottaison.
    await tester.scrollUntilVisible(find.text('Ajouter +'), 300);
    await tester.pumpAndSettle();
    expect(find.text('Vérifiée ✓'), findsOneWidget);
    expect(find.text('Ajouter +'), findsOneWidget);
  });

  testWidgets('Une tuile d info s édite et se met à jour', (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    await tester.scrollUntilVisible(find.text('Adresse Postale'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adresse Postale'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byType(TextField), '10 Avenue de la République, 75011 Paris');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(
        find.text('10 Avenue de la République, 75011 Paris'), findsOneWidget);
    expect(find.text('42 Rue de la Mairie, 75001 Paris'), findsNothing);
  });

  testWidgets(
      'E-mail et pseudo restent synchronisés avec la session et le profil',
      (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    await scrollTo(tester, 'Adresse e-mail');
    await tapVisible(tester, find.text('Adresse e-mail'));
    await typeVisible(tester, sheetField(0), 'camille@exemple.fr');
    await tapVisible(tester, sheetText('Enregistrer'));
    expect(find.text('camille@exemple.fr'), findsOneWidget);
    expect(find.text(AuthController.demoEmail), findsNothing);

    await scrollTo(tester, 'Nom d’utilisateur');
    await tapVisible(tester, find.text('Nom d’utilisateur'));
    await typeVisible(tester, sheetField(0), '@Camille.Test');
    await tapVisible(tester, sheetText('Enregistrer'));
    expect(find.text('camille.test'), findsOneWidget);

    await tapVisible(tester, find.text('Retour au profil'));
    expect(find.text('camille.test'), findsWidgets);
    await tapVisible(tester, find.text('Informations sur la personne'));
    await scrollTo(tester, 'Adresse e-mail');
    expect(find.text('camille@exemple.fr'), findsOneWidget);
  });

  testWidgets('La confirmation ronde affiche OK puis se retire',
      (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    await tester.scrollUntilVisible(find.text('Adresse Postale'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adresse Postale'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '1 Rue Neuve');
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('confirm-ok')), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('OK'), findsNothing);
    expect(find.text('1 Rue Neuve'), findsOneWidget);
  });

  testWidgets('Le profil s édite depuis l en-tête', (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    await tester.tap(find.text('Léo, 31 ans'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Camille');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Camille, 31 ans'), findsOneWidget);
  });

  testWidgets('Ajouter + ouvre un formulaire et vérifie le passeport',
      (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    await tester.scrollUntilVisible(find.text('Ajouter +'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter +'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'AB1234567');
    await tester.enterText(find.byType(TextField).at(1), '01/01/2030');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter la pièce'));
    await tester.pumpAndSettle();

    expect(find.text('Ajouter +'), findsNothing);
    expect(find.text('Vérifiée ✓'), findsNWidgets(2));
  });

  testWidgets('La CNI affiche l image complète avec la photo', (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    await tester.scrollUntilVisible(
        find.text("Carte Nationale d'Identité"), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text("Carte Nationale d'Identité"));
    await tester.pumpAndSettle();

    expect(find.text('N° DE LA CARTE'), findsOneWidget);
    expect(find.text('123456789012'), findsWidgets);
    expect(find.text('12/03/2031'), findsWidgets);
    expect(find.byKey(const Key('view-full-card')), findsOneWidget);

    // Visionneuse plein écran, recto puis verso.
    await tester.ensureVisible(find.byKey(const Key('view-full-card')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('view-full-card')));
    await tester.pumpAndSettle();
    expect(find.text('Recto de la carte'), findsOneWidget);
    await tester.tap(find.byTooltip('Voir le verso'));
    await tester.pumpAndSettle();
    expect(find.text('Verso de la carte'), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Fermer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('123456789012'), findsNothing);
  });

  testWidgets('La photo de profil se change puis revient aux initiales',
      (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    // Photo par défaut présente dans les avatars.
    expect(
      tester.widgetList<Image>(find.byType(Image)).any(
            (i) =>
                (i.image as AssetImage).assetName == MockData.avatarAssets[0],
          ),
      isTrue,
    );

    await tester.tap(find.byKey(const Key('edit-photo')));
    await tester.pumpAndSettle();
    expect(find.text('Photo de profil'), findsOneWidget);

    await tester.tap(find.byKey(const Key('avatar-option-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminé'));
    await tester.pumpAndSettle();
    expect(
      tester.widgetList<Image>(find.byType(Image)).any(
            (i) =>
                (i.image as AssetImage).assetName == MockData.avatarAssets[1],
          ),
      isTrue,
    );

    // Retour aux initiales : plus aucune image, monogramme restauré.
    await tester.tap(find.byKey(const Key('edit-photo')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Utiliser les initiales'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminé'));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
    expect(find.text('L'), findsWidgets);
  });

  testWidgets('Les paramètres s ouvrent et un interrupteur bascule',
      (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Paramètres'), findsOneWidget);

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications push'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).at(0)).value, isTrue);

    await tester.tap(find.text('Notifications push'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).at(0)).value, isFalse);
  });

  testWidgets('La recherche des paramètres filtre les sections',
      (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('settings-search')), 'notif');
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Confidentialité'), findsNothing);
  });

  testWidgets('Le thème sombre s applique en direct', (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Apparence').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();
    final ctx = tester.element(find.text('Apparence').first);
    expect(Theme.of(ctx).brightness, Brightness.dark);
  });

  testWidgets('Le profil public démarre à zéro et se remplit par l utilisateur',
      (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openProfile(tester);

    // Démarrage à zéro / vide : aucun contenu pré-rempli.
    expect(find.text('Informations sur la personne'), findsOneWidget);
    expect(find.text('Ajoutez votre emploi'), findsOneWidget);
    expect(find.text('Chef de projet mobilité urbaine'), findsNothing);
    expect(find.text('0'), findsWidgets);

    // Édition du profil : emploi, bio et compteurs.
    await tapVisible(tester, find.text('Modifier le profil'));
    await typeVisible(tester, sheetField(1), 'Ingénieure mobilité');
    await typeVisible(tester, sheetField(5), 'Ma bio perso.');
    await typeVisible(tester, sheetField(6), '5');
    await typeVisible(tester, sheetField(7), '120');
    await typeVisible(tester, sheetField(8), '80');
    await tapVisible(tester, sheetText('Enregistrer'));
    expect(find.text('Ingénieure mobilité'), findsWidgets);
    expect(find.text('Ma bio perso.'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);

    // Expérience créée par l'utilisateur.
    await scrollTo(tester, 'Aucune expérience pour le moment.');
    await tapVisible(tester, find.text('Ajouter une expérience'));
    await typeVisible(tester, sheetField(0), 'Conductrice de tram');
    await typeVisible(tester, sheetField(1), 'RATP');
    await tapVisible(tester, sheetText('Ajouter'));
    await scrollTo(tester, 'Conductrice de tram');
    expect(find.text('Conductrice de tram'), findsOneWidget);

    // Activité créée : une publication incrémente le compteur publications.
    await scrollTo(
        tester, 'Aucune activité. Publiez votre première actualité.');
    await tapVisible(tester, find.text('Publier une activité'));
    await typeVisible(tester, sheetField(0), 'Ma première publication');
    await tapVisible(tester, sheetText('Publier'));
    await scrollTo(tester, 'Ma première publication');
    expect(find.text('Ma première publication'), findsOneWidget);

    // Centre d'intérêt créé.
    await scrollTo(
        tester, 'Aucun centre d’intérêt. Ajoutez ce qui vous passionne.');
    await tapVisible(tester, find.text('Ajouter un centre d’intérêt'));
    await typeVisible(tester, sheetField(0), 'Vélo');
    await tapVisible(tester, sheetText('Ajouter'));
    await scrollTo(tester, 'Vélo');
    expect(find.text('Vélo'), findsOneWidget);

    // Retour en haut : publications = 5 + 1 publication = 6.
    await scrollTo(tester, 'Modifier le profil', delta: -300);
    expect(find.text('6'), findsOneWidget);
  });

  testWidgets('La recherche de comptes filtre et le suivi persiste',
      (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openProfile(tester);

    await scrollTo(tester, 'Suggestions pour vous');
    await typeVisible(tester, find.byType(TextField), 'awa');
    expect(find.text('Awa Diallo'), findsOneWidget);
    expect(find.text('Marc Lefèvre'), findsNothing);

    await tapVisible(tester, find.text('Suivre'));
    expect(find.text('Suivi ✓'), findsOneWidget);

    // Quitter puis revenir : le suivi est conservé.
    await tapVisible(tester, find.text('Informations sur la personne'));
    await tapVisible(tester, find.text('Retour au profil'));
    await scrollTo(tester, 'Suggestions pour vous');
    await typeVisible(tester, find.byType(TextField), 'awa');
    expect(find.text('Suivi ✓'), findsOneWidget);

    // Se désabonner repasse à « Suivre ».
    await tapVisible(tester, find.text('Suivi ✓'));
    expect(find.text('Suivre'), findsOneWidget);
  });

  testWidgets(
      'Informations sur la personne ouvre le Mon Compte puis retour au profil',
      (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));
    await openInfo(tester);

    expect(find.text('Mon Compte'), findsNWidgets(2));
    expect(find.text('Retour au profil'), findsOneWidget);

    await tester.tap(find.text('Retour au profil'));
    await tester.pumpAndSettle();
    expect(find.text('Informations sur la personne'), findsOneWidget);
    expect(find.text('Retour au profil'), findsNothing);
  });

  testWidgets('L onglet Transport filtre les départs et achète un ticket',
      (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));

    expect(find.text('Prochains départs'), findsOneWidget);
    await tester.tap(find.text('M1').first);
    await tester.pumpAndSettle();
    expect(find.text('La Défense'), findsOneWidget);
    expect(find.text('Gare de Lyon'), findsNothing);

    await tester.scrollUntilVisible(find.text('Acheter un ticket'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Acheter un ticket'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('OK'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Mes titres · 3 tickets'), findsOneWidget);
  });

  testWidgets('L onglet Service Publique recherche et crée une démarche',
      (tester) async {
    await tester.pumpWidget(const CiteConnectApp(startSignedIn: true));

    await tester.tap(find.text('Service Publique'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'CNI');
    await tester.pumpAndSettle();
    expect(find.text('Renouvellement CNI'), findsOneWidget);
    expect(find.text('Changement d’adresse'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();

    final vertical = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Nouvelle démarche'), 300,
        scrollable: vertical);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle démarche'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Attestation domicile');
    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Attestation domicile'), -300,
        scrollable: vertical);
    await tester.pumpAndSettle();
    expect(find.text('Attestation domicile'), findsOneWidget);
  });

  testWidgets('L accueil propose connexion et inscription', (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const CiteConnectApp());
    await tester.pumpAndSettle();

    expect(find.text('Bienvenue sur CiteConnect'), findsOneWidget);
    expect(find.text('Créer un compte'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Continuer avec Google'), findsOneWidget);
    expect(find.text('Continuer avec Apple'), findsOneWidget);
    expect(find.text('Prochains départs'), findsNothing);
  });

  testWidgets(
      'La connexion e-mail refuse un mauvais mot de passe puis ouvre l app',
      (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const CiteConnectApp(demoPassword: _demoFixture));
    await tester.pumpAndSettle();

    await tapVisible(tester, inWelcome(find.text('Se connecter')));
    expect(find.text('Mot de passe oublié ?'), findsOneWidget);

    await tapVisible(tester, inLogin(find.text('Se connecter')));
    expect(find.text('Saisissez votre e-mail.'), findsOneWidget);

    await typeVisible(tester, inLogin(find.byType(TextField)).at(0),
        AuthController.demoEmail);
    await typeVisible(tester, inLogin(find.byType(TextField)).at(1), 'mauvais');
    await tapVisible(tester, inLogin(find.text('Se connecter')),
        settleFirst: true, settleAfter: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.textContaining('Compte ou mot de passe incorrect'),
        findsOneWidget);

    await typeVisible(tester, inLogin(find.byType(TextField)).at(1),
        _demoFixture);
    await tapVisible(tester, inLogin(find.text('Se connecter')),
        settleFirst: true, settleAfter: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('Prochains départs'), findsOneWidget);
  });

  testWidgets('L inscription exige les conditions puis crée la session',
      (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const CiteConnectApp());
    await tester.pumpAndSettle();

    await tapVisible(tester, inWelcome(find.text('Créer un compte')));

    await typeVisible(
        tester, inSignup(find.byType(TextField)).at(0), 'Camille Durand');
    await typeVisible(
        tester, inSignup(find.byType(TextField)).at(1), 'camille@exemple.fr');
    await typeVisible(
        tester, inSignup(find.byType(TextField)).at(2), 'citas123');
    await typeVisible(
        tester, inSignup(find.byType(TextField)).at(3), 'different');
    await tapVisible(tester, inSignup(find.text('Créer mon compte')));
    expect(find.text('Les mots de passe diffèrent.'), findsOneWidget);

    await typeVisible(
        tester, inSignup(find.byType(TextField)).at(3), 'citas123');
    await tapVisible(tester, inSignup(find.text('Créer mon compte')));
    expect(find.textContaining('Acceptez les conditions'), findsOneWidget);

    await tapVisible(tester, inSignup(find.byKey(const Key('accept-terms'))));
    await tapVisible(tester, inSignup(find.text('Créer mon compte')),
        settleFirst: true, settleAfter: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('Prochains départs'), findsOneWidget);
  });

  testWidgets('Google ouvre une session et la déconnexion ramène à l accueil',
      (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const CiteConnectApp());
    await tester.pumpAndSettle();

    await tapVisible(tester, inWelcome(find.text('Continuer avec Google')),
        settleFirst: true, settleAfter: false);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('Prochains départs'), findsOneWidget);

    await tapVisible(tester, find.text('Mon Compte'));
    await tapVisible(tester, find.text('Informations sur la personne'));
    await tapVisible(tester, find.byKey(const Key('open-settings')));
    await tapVisible(tester, find.text('Déconnexion'));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Déconnexion'));
    expect(find.text('Bienvenue sur CiteConnect'), findsOneWidget);
  });
}
