import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'privacy_policy_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Masquer la barre d'état système pour une expérience plus immersive si désiré,
  // ou simplement configurer les couleurs de la barre d'état.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFb45309), // Couleur ambre foncée
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const WesleyApp());
}

class WesleyApp extends StatelessWidget {
  const WesleyApp({super.key, this.home});

  /// Permet de substituer l'écran d'accueil dans les tests : `WebViewScreen`
  /// instancie une vraie `InAppWebView`, impossible à monter sans
  /// implémentation de plateforme.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Famille Wesley',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFb45309), // Couleur ambre #b45309
          primary: const Color(0xFFb45309),
          surface: Colors.white,
        ),
      ),
      home: home ?? const WebViewScreen(),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? _webViewController;
  final String _initialUrl = "https://heritage-wesley.netlify.app/";

  // États de l'application
  double _progress = 0;
  bool _isLoading = true;
  bool _isOffline = false;

  // Gestion de la connectivité
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _checkInitialConnectivity();
    _subscribeToConnectivityChanges();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  // Vérifier la connexion initiale
  Future<void> _checkInitialConnectivity() async {
    try {
      final List<ConnectivityResult> results = await _connectivity
          .checkConnectivity();
      _updateConnectionStatus(results);
    } on PlatformException catch (e) {
      debugPrint("Impossible de vérifier la connectivité: $e");
    }
  }

  // S'abonner aux changements de connexion
  void _subscribeToConnectivityChanges() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      _updateConnectionStatus(results);
    });
  }

  // Mettre à jour l'état hors-ligne.
  // On n'agit que sur une VRAIE transition : connectivity_plus émet souvent
  // des événements dupliqués (Wi-Fi <-> réseau mobile) qui provoquaient des
  // rechargements intempestifs de la page.
  void _updateConnectionStatus(List<ConnectivityResult> results) {
    final bool offline =
        results.isEmpty || results.contains(ConnectivityResult.none);

    if (offline == _isOffline) return; // Aucun changement d'état

    // On vient de retrouver la connexion (offline -> online)
    final bool cameBackOnline = _isOffline && !offline;

    setState(() {
      _isOffline = offline;
    });

    // Recharger uniquement après une reconnexion, et jamais à chaque event.
    // La WebView reste montée dans l'arbre : _webViewController est donc
    // toujours valide (contrairement à un widget démonté puis recréé).
    if (cameBackOnline && _webViewController != null) {
      _webViewController?.reload();
    }
  }

  // Tenter de recharger la page depuis l'écran hors-ligne.
  // _checkInitialConnectivity déclenche lui-même le rechargement si on est
  // de nouveau en ligne, inutile de le faire deux fois.
  Future<void> _retryConnection() async {
    await _checkInitialConnectivity();
  }

  // Gérer la déconnexion de l'utilisateur
  Future<void> _handleLogout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Déconnexion',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Êtes-vous sûr de vouloir vous déconnecter de l\'application ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
              child: const Text('Se déconnecter'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        // 1. Effacer les cookies de la WebView
        final cookieManager = CookieManager.instance();
        await cookieManager.deleteAllCookies();

        // 2. Effacer le stockage local et le stockage de session via JS
        await _webViewController?.evaluateJavascript(
          source: "window.localStorage.clear(); window.sessionStorage.clear();",
        );

        // 3. Effacer le cache de la WebView
        await InAppWebViewController.clearAllCache();

        // 4. Recharger l'URL initiale
        await _webViewController?.loadUrl(
          urlRequest: URLRequest(url: WebUri(_initialUrl)),
        );

        // 5. Afficher une confirmation à l'utilisateur
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Déconnexion réussie'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Color(0xFFb45309),
            ),
          );
        }
      } catch (e) {
        debugPrint("Erreur lors de la déconnexion : $e");
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erreur lors de la déconnexion'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  // Un intent Android peut porter une URL de repli
  // (S.browser_fallback_url=...) à charger dans la WebView quand
  // l'application cible n'est pas installée sur l'appareil.
  Future<void> _loadIntentFallback(
    InAppWebViewController controller,
    String intentUrl,
  ) async {
    final match = RegExp(
      r'S\.browser_fallback_url=([^;]+)',
    ).firstMatch(intentUrl);
    if (match == null) return;

    try {
      final fallbackUrl = Uri.decodeComponent(match.group(1)!);
      await controller.loadUrl(
        urlRequest: URLRequest(url: WebUri(fallbackUrl)),
      );
    } catch (e) {
      debugPrint("URL de repli illisible dans l'intent ($intentUrl) : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        final controller = _webViewController;
        if (controller != null && await controller.canGoBack()) {
          // Naviguer vers l'arrière dans la WebView
          controller.goBack();
        } else {
          // Quitter l'application si on ne peut plus revenir en arrière
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF8F5), // Fond crème chaud premium
        appBar: AppBar(
          backgroundColor: const Color(0xFFb45309),
          foregroundColor: Colors.white,
          title: const Text(
            'Famille Wesley',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
              onSelected: (value) {
                if (value == 'privacy') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  );
                } else if (value == 'logout') {
                  _handleLogout(context);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'privacy',
                  child: Row(
                    children: [
                      Icon(
                        Icons.privacy_tip_rounded,
                        color: Color(0xFFb45309),
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text('Règles de confidentialité'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text('Déconnexion'),
                    ],
                  ),
                ),
              ],
            ),
          ],
          elevation: 0,
        ),
        body: SafeArea(
          child: Stack(
            children: [
              // 1. La WebView
              // Toujours montée, y compris hors-ligne : la démonter faisait
              // perdre l'état de la page et invalider _webViewController.
              // L'écran hors-ligne se contente de la recouvrir (voir plus bas).
              InAppWebView(
                initialUrlRequest: URLRequest(url: WebUri(_initialUrl)),
                initialSettings: InAppWebViewSettings(
                  javaScriptEnabled: true,
                  domStorageEnabled:
                      true, // Crucial pour les fonctionnalités PWA / cache local
                  databaseEnabled: true,
                  useShouldOverrideUrlLoading: true,
                  javaScriptCanOpenWindowsAutomatically: true,
                  supportMultipleWindows: true,
                  thirdPartyCookiesEnabled: true,
                  mediaPlaybackRequiresUserGesture: false,
                  // Jamais de contenu non chiffré (HTTP) à l'intérieur d'une
                  // page HTTPS : c'est le réglage sécurisé par défaut d'Android,
                  // rendu explicite ici. Le site est servi intégralement en HTTPS.
                  mixedContentMode: MixedContentMode.MIXED_CONTENT_NEVER_ALLOW,
                  // Pas d'accès file:// depuis/vers l'extérieur : inutile pour du
                  // contenu distant et constitue une faille classique de WebView.
                  allowFileAccessFromFileURLs: false,
                  allowUniversalAccessFromFileURLs: false,
                  cacheMode: CacheMode
                      .LOAD_DEFAULT, // Utilise le cache HTTP standard + Service Workers
                  supportZoom: false,
                ),
                onWebViewCreated: (controller) {
                  _webViewController = controller;
                },
                shouldOverrideUrlLoading: (controller, navigationAction) async {
                  final uri = navigationAction.request.url;
                  if (uri == null) {
                    return NavigationActionPolicy.ALLOW;
                  }

                  final String urlString = uri.toString();
                  final String scheme = uri.scheme.toLowerCase();

                  // Autoriser la navigation standard pour http et https
                  if (scheme == 'http' || scheme == 'https') {
                    return NavigationActionPolicy.ALLOW;
                  }

                  // Schémas d'applications externes (intent, wave, orange, tel,
                  // whatsapp, mailto, sms, etc.).
                  //
                  // On n'utilise PAS canLaunchUrl comme pré-test : sur Android
                  // 11+ il renvoie `false` pour tout schéma non déclaré dans
                  // <queries> du manifest, ce qui faisait échouer silencieusement
                  // la plupart des liens. On tente directement le lancement et on
                  // rattrape l'exception si aucune application ne sait le traiter.
                  bool launched = false;
                  try {
                    launched = await launchUrl(
                      Uri.parse(urlString),
                      mode: LaunchMode.externalApplication,
                    );
                  } catch (e) {
                    debugPrint(
                      "Impossible d'ouvrir l'URL externe ($urlString) : $e",
                    );
                  }

                  // Repli pour les intents Android non aboutis
                  if (!launched && urlString.startsWith('intent://')) {
                    await _loadIntentFallback(controller, urlString);
                  }

                  return NavigationActionPolicy.CANCEL;
                },
                onCreateWindow: (controller, createWindowAction) async {
                  final url = createWindowAction.request.url;
                  if (url != null) {
                    // Rediriger la fenêtre popup vers la WebView principale
                    await controller.loadUrl(urlRequest: URLRequest(url: url));
                  }
                  return true;
                },
                onProgressChanged: (controller, progress) {
                  setState(() {
                    _progress = progress / 100.0;
                    if (progress >= 100) {
                      _isLoading = false;
                    }
                  });
                },
                onLoadStop: (controller, url) async {
                  setState(() {
                    _isLoading = false;
                  });
                },
                onReceivedError: (controller, request, error) {
                  final isMainFrame = request.isForMainFrame ?? true;
                  final urlString = request.url.toString();
                  // Déclencher l'état hors-ligne uniquement pour la trame principale sur des liens HTTP/HTTPS
                  if (isMainFrame &&
                      (urlString.startsWith('http://') ||
                          urlString.startsWith('https://'))) {
                    if (error.type ==
                            WebResourceErrorType.CANNOT_CONNECT_TO_HOST ||
                        error.type == WebResourceErrorType.HOST_LOOKUP ||
                        error.type == WebResourceErrorType.TIMEOUT ||
                        error.type ==
                            WebResourceErrorType.NETWORK_CONNECTION_LOST ||
                        error.type ==
                            WebResourceErrorType.NOT_CONNECTED_TO_INTERNET) {
                      setState(() {
                        _isOffline = true;
                      });
                    }
                  }
                },
              ),

              // 2. Écran de chargement initial (Splash Loader)
              if (_isLoading && !_isOffline)
                Positioned.fill(
                  child: Container(
                    color: const Color(
                      0xFFb45309,
                    ), // Couleur ambre de la marque
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icône Croix minimaliste (comme le SVG d'origine)
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.church_rounded, // Icône église/foi appropriée
                            size: 48,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          "Famille Wesley",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Bibliothèque méthodiste",
                          style: TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                        const SizedBox(height: 48),
                        // Barre de progression ou spinner linéaire
                        SizedBox(
                          width: 150,
                          height: 4,
                          child: LinearProgressIndicator(
                            value: _progress > 0 ? _progress : null,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // 3. Écran Hors-ligne Premium
              if (_isOffline)
                Positioned.fill(
                  child: Container(
                    color: const Color(0xFFFDF8F5), // Fond crème chaleureux
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFEE2E2), // Rouge clair doux
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.wifi_off_rounded,
                            size: 50,
                            color: Color(0xFFEF4444), // Rouge
                          ),
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          "Connexion perdue",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Veuillez vérifier votre connexion Internet pour consulter les dernières biographies, sermons et cantiques.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4B5563),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton.icon(
                          onPressed: _retryConnection,
                          icon: const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                          ),
                          label: const Text(
                            "Réessayer",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFFb45309,
                            ), // Couleur ambre de la marque
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
