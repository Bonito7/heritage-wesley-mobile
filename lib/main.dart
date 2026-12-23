import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'l10n/app_strings.dart';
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

class WesleyApp extends StatefulWidget {
  const WesleyApp({super.key});

  @override
  State<WesleyApp> createState() => _WesleyAppState();
}

class _WesleyAppState extends State<WesleyApp> with WidgetsBindingObserver {
  late String _code;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _code = AppStrings.resolve(WidgetsBinding.instance.platformDispatcher.locale);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final locale = (locales != null && locales.isNotEmpty)
        ? locales.first
        : WidgetsBinding.instance.platformDispatcher.locale;
    final next = AppStrings.resolve(locale);
    if (next != _code) setState(() => _code = next);
  }

  @override
  Widget build(BuildContext context) {
    return AppText(
      code: _code,
      child: MaterialApp(
      title: AppStrings.text(_code, 'app_name'),
      locale: Locale(_code),
      builder: (context, child) {
        return Directionality(
          textDirection: AppStrings.direction(_code),
          child: child ?? const SizedBox.shrink(),
        );
      },
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFb45309), // Couleur ambre #b45309
          primary: const Color(0xFFb45309),
          surface: Colors.white,
        ),
      ),
      home: const WebViewScreen(),
      ),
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

  // Mettre à jour l'état hors-ligne
  void _updateConnectionStatus(List<ConnectivityResult> results) {
    final bool offline =
        results.isEmpty || results.contains(ConnectivityResult.none);
    setState(() {
      _isOffline = offline;
    });

    // Si on retrouve la connexion, on recharge la WebView
    if (!offline && _webViewController != null) {
      _webViewController?.reload();
    }
  }

  // Tenter de recharger la page
  Future<void> _retryConnection() async {
    await _checkInitialConnectivity();
    if (!_isOffline && _webViewController != null) {
      _webViewController?.reload();
    }
  }

  // Gérer la déconnexion de l'utilisateur
  Future<void> _handleLogout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final dialog = AppText.of(context);
        return AlertDialog(
          title: Text(
            dialog.t('logout_title'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(dialog.t('logout_body')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(dialog.t('cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
              child: Text(dialog.t('logout_confirm')),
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
          source: """
            (function() {
              try {
                var lang = window.localStorage.getItem('heritageWesley_lang');
                window.localStorage.clear();
                window.sessionStorage.clear();
                if (lang) window.localStorage.setItem('heritageWesley_lang', lang);
              } catch (e) {}
            })();
          """,
        );

        // 3. Effacer le cache de la WebView
        await InAppWebViewController.clearAllCache();

        // 4. Recharger l'URL initiale
        await _webViewController?.loadUrl(
          urlRequest: URLRequest(url: WebUri(_initialUrl)),
        );

        // 5. Afficher une confirmation à l'utilisateur
        if (context.mounted) {
          final strings = AppText.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(strings.t('logout_ok')),
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFFb45309),
            ),
          );
        }
      } catch (e) {
        debugPrint("Erreur lors de la déconnexion : $e");
        if (context.mounted) {
          final strings = AppText.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(strings.t('logout_error')),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppText.of(context);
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
          title: Text(
            strings.t('app_name'),
            style: const TextStyle(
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
                PopupMenuItem(
                  value: 'privacy',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.privacy_tip_rounded,
                        color: Color(0xFFb45309),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(strings.t('menu_privacy')),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.logout_rounded,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(strings.t('menu_logout')),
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
              if (!_isOffline)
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
                    mixedContentMode:
                        MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                    allowFileAccessFromFileURLs: true,
                    allowUniversalAccessFromFileURLs: true,
                    cacheMode: CacheMode
                        .LOAD_DEFAULT, // Utilise le cache HTTP standard + Service Workers
                    supportZoom: false,
                  ),
                  onWebViewCreated: (controller) {
                    _webViewController = controller;
                    // Handler JS pour ouvrir les URLs externes (YouTube, etc.)
                    controller.addJavaScriptHandler(
                      handlerName: 'openExternal',
                      callback: (args) async {
                        if (args.isNotEmpty) {
                          final urlStr = args[0] as String;
                          try {
                            final uri = Uri.parse(urlStr);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          } catch (e) {
                            debugPrint('Erreur openExternal: $e');
                          }
                        }
                        return null;
                      },
                    );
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
                      // Intercepter les liens YouTube pour les ouvrir dans l'app native
                      final host = uri.host.toLowerCase();
                      if (host.contains('youtube.com') || host.contains('youtu.be')) {
                        try {
                          final Uri launchUri = Uri.parse(urlString);
                          if (await canLaunchUrl(launchUri)) {
                            await launchUrl(
                              launchUri,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        } catch (e) {
                          debugPrint("Erreur ouverture YouTube: $e");
                        }
                        return NavigationActionPolicy.CANCEL;
                      }
                      return NavigationActionPolicy.ALLOW;
                    }

                    // Pour les schémas d'applications externes (intent, wave, orange, tel, whatsapp, etc.)
                    try {
                      final Uri launchUri = Uri.parse(urlString);
                      if (await canLaunchUrl(launchUri)) {
                        await launchUrl(
                          launchUri,
                          mode: LaunchMode.externalApplication,
                        );
                      } else if (urlString.startsWith('intent://')) {
                        // Tenter d'extraire la fallback URL si présente dans l'intent Android
                        final fallbackMatch = RegExp(
                          r'S\.browser_fallback_url=([^;]+)',
                        ).firstMatch(urlString);
                        if (fallbackMatch != null) {
                          final fallbackUrl = Uri.decodeComponent(
                            fallbackMatch.group(1)!,
                          );
                          await controller.loadUrl(
                            urlRequest: URLRequest(url: WebUri(fallbackUrl)),
                          );
                        }
                      }
                    } catch (e) {
                      debugPrint(
                        "Erreur lors du traitement de l'URL externe ($urlString) : $e",
                      );
                    }

                    return NavigationActionPolicy.CANCEL;
                  },
                  onCreateWindow: (controller, createWindowAction) async {
                    // Fallback si le handler JS n'a pas capturé l'URL
                    final url = createWindowAction.request.url;
                    if (url != null) {
                      final host = url.host.toLowerCase();
                      if (host.contains('youtube.com') ||
                          host.contains('youtu.be')) {
                        try {
                          final launchUri = Uri.parse(url.toString());
                          if (await canLaunchUrl(launchUri)) {
                            await launchUrl(
                              launchUri,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        } catch (e) {
                          debugPrint("Erreur ouverture YouTube (createWindow): $e");
                        }
                        return true;
                      }
                      await controller.loadUrl(
                        urlRequest: URLRequest(url: url),
                      );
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
                    // Intercepter window.open côté JS pour envoyer l'URL à Flutter
                    await controller.evaluateJavascript(source: """
                      (function() {
                        var _origOpen = window.open;
                        window.open = function(url, target, features) {
                          if (url && (url.indexOf('youtube.com') !== -1 || url.indexOf('youtu.be') !== -1)) {
                            window.flutter_inappwebview.callHandler('openExternal', url);
                            return null;
                          }
                          return _origOpen ? _origOpen.call(window, url, target, features) : null;
                        };
                      })();
                    """);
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
                        Text(
                          strings.t('app_name'),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.t('splash_tag'),
                          style: const TextStyle(fontSize: 14, color: Colors.white70),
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
                        Text(
                          strings.t('offline_title'),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          strings.t('offline_body'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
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
                          label: Text(
                            strings.t('retry'),
                            style: const TextStyle(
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
