import 'dart:async';
import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_i18n.dart';
import 'privacy_policy_screen.dart';
import 'youtube_links.dart';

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

/// Langue courante de l'interface native, partagée par tous les écrans.
/// Initialisée avec la langue du système si elle fait partie des 20 langues
/// prises en charge, sinon en français.
final ValueNotifier<String> appLanguage = ValueNotifier<String>(
  AppI18n.resolve(
    WidgetsBinding.instance.platformDispatcher.locale.languageCode,
  ),
);

class WesleyApp extends StatelessWidget {
  const WesleyApp({super.key, this.home});

  /// Permet de substituer l'écran d'accueil dans les tests : `WebViewScreen`
  /// instancie une vraie `InAppWebView`, impossible à monter sans
  /// implémentation de plateforme.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLanguage,
      builder: (context, lang, _) {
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
      },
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

  /// Indique seulement l'état du réseau (sert à choisir le mode de cache).
  /// Ne déclenche JAMAIS à lui seul l'affichage de l'écran hors-ligne.
  bool _isOffline = false;

  /// `true` uniquement quand le chargement de la page principale a réellement
  /// échoué (aucune version en cache / Service Worker disponible) : l'écran
  /// natif hors-ligne recouvre alors la WebView.
  bool _hasError = false;

  /// `true` si la navigation principale en cours s'est terminée en erreur.
  bool _mainFrameFailed = false;

  // Gestion de la connectivité
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  // Synchronisation périodique légère de la langue avec l'application web.
  Timer? _languageSyncTimer;

  /// Dernière URL YouTube ouverte hors WebView, pour ignorer les doublons
  /// (window.open + onCreateWindow + shouldOverrideUrlLoading sur un même tap).
  String? _lastYoutubeLaunchUrl;
  DateTime? _lastYoutubeLaunchAt;

  /// Clés `localStorage` utilisées par l'application web pour mémoriser la
  /// langue. `heritageWesley_lang` est la clé demandée ; `wesleyLang` est la
  /// clé réellement utilisée par le site heritage-wesley.netlify.app.
  static const String _langStorageKeysJs =
      "['heritageWesley_lang', 'wesleyLang']";

  /// Script injecté au début de chaque chargement :
  /// - lit la langue enregistrée par l'application web ;
  /// - intercepte `localStorage.setItem` / `removeItem` / `clear` pour être
  ///   prévenu immédiatement quand l'utilisateur change de langue dans la
  ///   page (l'événement `storage` n'est pas émis dans le même document) ;
  /// - notifie Flutter via le handler JavaScript `wesleyLangChanged`.
  static const String _languageBridgeJs =
      """
(function () {
  if (window.__wesleyNativeLangBridge) {
    try { window.__wesleyNativeLangBridge.report(); } catch (e) {}
    return;
  }
  var KEYS = $_langStorageKeysJs;
  function current() {
    for (var i = 0; i < KEYS.length; i++) {
      try {
        var v = window.localStorage.getItem(KEYS[i]);
        if (v) { return v; }
      } catch (e) {}
    }
    return null;
  }
  function report() {
    try {
      var v = current();
      if (v && window.flutter_inappwebview &&
          window.flutter_inappwebview.callHandler) {
        window.flutter_inappwebview.callHandler('wesleyLangChanged', v);
      }
    } catch (e) {}
  }
  try {
    var proto = window.Storage.prototype;
    var origSet = proto.setItem;
    var origRemove = proto.removeItem;
    var origClear = proto.clear;
    proto.setItem = function (k, v) {
      var r = origSet.apply(this, arguments);
      if (this === window.localStorage && KEYS.indexOf(String(k)) !== -1) {
        report();
      }
      return r;
    };
    proto.removeItem = function (k) {
      var r = origRemove.apply(this, arguments);
      if (this === window.localStorage && KEYS.indexOf(String(k)) !== -1) {
        report();
      }
      return r;
    };
    proto.clear = function () {
      var r = origClear.apply(this, arguments);
      if (this === window.localStorage) { report(); }
      return r;
    };
  } catch (e) {}
  window.addEventListener('storage', function (e) {
    if (!e || !e.key || KEYS.indexOf(e.key) !== -1) { report(); }
  });
  window.__wesleyNativeLangBridge = { report: report, current: current };
  report();
})();
""";

  /// Script qui renvoie la langue enregistrée par l'application web.
  static const String _readLanguageJs =
      """
(function () {
  var KEYS = $_langStorageKeysJs;
  for (var i = 0; i < KEYS.length; i++) {
    try {
      var v = window.localStorage.getItem(KEYS[i]);
      if (v) { return v; }
    } catch (e) {}
  }
  return null;
})();
""";

  /// Intercepte `window.open` pour les URL YouTube : le site des cantiques
  /// ouvre `https://www.youtube.com/results?...` avec `_blank`. On envoie
  /// l'URL à Flutter et on n'ouvre pas de popup dans la WebView.
  /// Les autres `window.open` conservent le comportement d'origine.
  static const String _youtubeWindowOpenJs = """
(function () {
  if (window.__wesleyYoutubeOpenBridge) { return; }
  window.__wesleyYoutubeOpenBridge = true;
  var origOpen = window.open;
  function isYoutubeHost(host) {
    host = String(host || '').toLowerCase();
    if (!host) { return false; }
    if (host.charAt(host.length - 1) === '.') {
      host = host.slice(0, -1);
    }
    var domains = ['youtube.com', 'youtu.be', 'youtube-nocookie.com'];
    for (var i = 0; i < domains.length; i++) {
      var d = domains[i];
      if (host === d || host.slice(-(d.length + 1)) === '.' + d) {
        return true;
      }
    }
    return false;
  }
  function parseHttpUrl(url) {
    try {
      var parsed = new URL(String(url), window.location.href);
      if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') {
        return null;
      }
      return parsed;
    } catch (e) {
      return null;
    }
  }
  function isYoutubeUrl(url) {
    var parsed = parseHttpUrl(url);
    return !!(parsed && isYoutubeHost(parsed.hostname));
  }
  function openExternally(url) {
    try {
      if (window.flutter_inappwebview &&
          window.flutter_inappwebview.callHandler) {
        window.flutter_inappwebview.callHandler(
          'openYoutubeExternal',
          String(url)
        );
        return true;
      }
    } catch (e) {}
    return false;
  }
  window.open = function (url, target, features) {
    var parsed = url ? parseHttpUrl(url) : null;
    if (parsed && isYoutubeHost(parsed.hostname) &&
        openExternally(parsed.href)) {
      return null;
    }
    return origOpen ? origOpen.call(window, url, target, features) : null;
  };
  document.addEventListener('click', function (ev) {
    try {
      var t = ev.target;
      while (t && t.tagName !== 'A') { t = t.parentElement; }
      if (!t || !t.href || !isYoutubeUrl(t.href)) { return; }
      if (openExternally(t.href)) {
        ev.preventDefault();
        ev.stopPropagation();
      }
    } catch (e) {}
  }, true);
})();
""";

  /// Déconnexion : efface les données de session (téléphone, accès payant…)
  /// tout en conservant la langue choisie par l'utilisateur.
  static const String _logoutJs =
      """
(function () {
  var KEYS = $_langStorageKeysJs;
  var saved = {};
  for (var i = 0; i < KEYS.length; i++) {
    try {
      var v = window.localStorage.getItem(KEYS[i]);
      if (v !== null) { saved[KEYS[i]] = v; }
    } catch (e) {}
  }
  try { window.localStorage.clear(); } catch (e) {}
  try { window.sessionStorage.clear(); } catch (e) {}
  for (var k in saved) {
    if (Object.prototype.hasOwnProperty.call(saved, k)) {
      try { window.localStorage.setItem(k, saved[k]); } catch (e) {}
    }
  }
})();
""";

  String _t(String key) => AppI18n.t(appLanguage.value, key);

  @override
  void initState() {
    super.initState();
    _checkInitialConnectivity();
    _subscribeToConnectivityChanges();
    _languageSyncTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _syncLanguageFromWeb();
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _languageSyncTimer?.cancel();
    super.dispose();
  }

  // Applique une langue venant de l'application web, si elle est prise en
  // charge et différente de la langue courante.
  void _applyWebLanguage(dynamic raw) {
    if (raw == null) return;
    var value = raw.toString().trim();
    // evaluateJavascript peut renvoyer une chaîne JSON entre guillemets.
    if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) {
      value = value.substring(1, value.length - 1);
    }
    final String? lang = AppI18n.normalize(value);
    if (lang != null && lang != appLanguage.value) {
      appLanguage.value = lang;
    }
  }

  // Lit la langue mémorisée par l'application web dans le localStorage.
  Future<void> _syncLanguageFromWeb() async {
    final controller = _webViewController;
    if (controller == null || !mounted) return;
    try {
      final result = await controller.evaluateJavascript(
        source: _readLanguageJs,
      );
      if (mounted) _applyWebLanguage(result);
    } catch (e) {
      // Page pas encore prête ou WebView détruite : on réessaiera plus tard.
    }
  }

  // Vérifier la connexion initiale
  Future<void> _checkInitialConnectivity() async {
    try {
      final List<ConnectivityResult> results = await _connectivity
          .checkConnectivity();
      await _updateConnectionStatus(results);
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

  // Mettre à jour l'état du réseau.
  // On n'agit que sur une VRAIE transition : connectivity_plus émet souvent
  // des événements dupliqués (Wi-Fi <-> réseau mobile) qui provoquaient des
  // rechargements intempestifs de la page.
  //
  // Hors-ligne, on ne bloque PAS la WebView : elle tente de servir la page
  // depuis son cache HTTP / le Service Worker (mode LOAD_CACHE_ELSE_NETWORK).
  // L'écran hors-ligne natif n'apparaît que si ce chargement échoue vraiment.
  Future<void> _updateConnectionStatus(List<ConnectivityResult> results) async {
    final bool offline =
        results.isEmpty || results.contains(ConnectivityResult.none);

    if (offline == _isOffline) return; // Aucun changement d'état

    // On vient de retrouver la connexion (offline -> online)
    final bool cameBackOnline = _isOffline && !offline;

    if (mounted) {
      setState(() {
        _isOffline = offline;
      });
    } else {
      _isOffline = offline;
    }

    await _applyCacheMode(preferCache: offline);

    // Recharger uniquement après une reconnexion, et jamais à chaque event.
    // La WebView reste montée dans l'arbre : _webViewController est donc
    // toujours valide (contrairement à un widget démonté puis recréé).
    if (cameBackOnline && _webViewController != null) {
      await _reloadContent();
    }
  }

  // Choisit le mode de cache : hors-ligne, on privilégie le cache HTTP
  // (même expiré) ; en ligne, comportement standard + Service Workers.
  Future<void> _applyCacheMode({required bool preferCache}) async {
    final controller = _webViewController;
    if (controller == null) return;
    try {
      final settings = await controller.getSettings();
      if (settings == null) return;
      settings.cacheMode = preferCache
          ? CacheMode.LOAD_CACHE_ELSE_NETWORK
          : CacheMode.LOAD_DEFAULT;
      await controller.setSettings(settings: settings);
    } catch (e) {
      debugPrint("Impossible de modifier le mode de cache : $e");
    }
  }

  // Recharge la page : retour à l'URL initiale si l'écran d'erreur est
  // affiché (la page d'erreur du navigateur a pu remplacer l'historique),
  // simple rechargement sinon.
  Future<void> _reloadContent() async {
    final controller = _webViewController;
    if (controller == null) return;
    _mainFrameFailed = false;
    try {
      if (_hasError) {
        await controller.loadUrl(
          urlRequest: URLRequest(url: WebUri(_initialUrl)),
        );
      } else {
        await controller.reload();
      }
    } catch (e) {
      debugPrint("Rechargement impossible : $e");
    }
  }

  // Bouton « Réessayer » de l'écran hors-ligne : on retente le chargement.
  // L'écran natif reste affiché tant que la page n'a pas été chargée avec
  // succès, pour ne jamais laisser apparaître la page d'erreur du navigateur.
  Future<void> _retryConnection() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _progress = 0;
      });
    }
    await _checkInitialConnectivity();
    await _reloadContent();
  }

  // Le chargement de la page principale a échoué : on masque immédiatement
  // la WebView derrière l'écran natif.
  void _onMainFrameFailed() {
    _mainFrameFailed = true;
    if (!mounted) return;
    setState(() {
      _hasError = true;
      _isLoading = false;
    });
  }

  bool _isWebUrl(String url) =>
      url.startsWith('http://') || url.startsWith('https://');

  /// Ouvre une URL YouTube hors de la WebView (application YouTube si elle
  /// est installée, sinon le navigateur). Un même tap ne doit lancer qu'une
  /// seule ouverture. En cas d'échec, on journalise : la page courante reste
  /// affichée, sans planter.
  ///
  /// Comme pour les autres liens externes, on n'utilise PAS `canLaunchUrl`
  /// comme pré-test (voir le commentaire de `shouldOverrideUrlLoading`).
  Future<void> _openYoutubeExternally(String urlString) async {
    if (!isYoutubeUrl(urlString)) return;

    final DateTime now = DateTime.now();
    if (_lastYoutubeLaunchUrl == urlString &&
        _lastYoutubeLaunchAt != null &&
        now.difference(_lastYoutubeLaunchAt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastYoutubeLaunchUrl = urlString;
    _lastYoutubeLaunchAt = now;

    try {
      final bool launched = await launchUrl(
        Uri.parse(urlString),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        debugPrint("Aucune application n'a pu ouvrir YouTube ($urlString)");
      }
    } catch (e) {
      debugPrint("Impossible d'ouvrir YouTube ($urlString) : $e");
    }
  }

  /// Réinjecte le pont `window.open` après un chargement ou une navigation
  /// interne, au cas où le document aurait été recréé.
  Future<void> _injectYoutubeWindowOpenBridge(
    InAppWebViewController controller,
  ) async {
    try {
      await controller.evaluateJavascript(source: _youtubeWindowOpenJs);
    } catch (e) {
      debugPrint("Injection du pont YouTube impossible : $e");
    }
  }

  // Gérer la déconnexion de l'utilisateur
  Future<void> _handleLogout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: AppI18n.textDirectionOf(appLanguage.value),
          child: AlertDialog(
            title: Text(
              _t('logoutTitle'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Text(_t('logoutMessage')),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(_t('cancel')),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                child: Text(_t('logoutConfirm')),
              ),
            ],
          ),
        );
      },
    );

    if (confirm == true) {
      try {
        // 1. Effacer les cookies de la WebView
        final cookieManager = CookieManager.instance();
        await cookieManager.deleteAllCookies();

        // 2. Effacer le stockage local et le stockage de session via JS,
        //    en conservant la langue choisie (heritageWesley_lang / wesleyLang)
        await _webViewController?.evaluateJavascript(source: _logoutJs);

        // 3. Recharger l'URL initiale
        //    (le cache HTTP n'est PAS vidé : il permet la consultation
        //    hors-ligne et ne contient aucune donnée de session.)
        await _webViewController?.loadUrl(
          urlRequest: URLRequest(url: WebUri(_initialUrl)),
        );

        // 4. Afficher une confirmation à l'utilisateur
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_t('logoutSuccess')),
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFFb45309),
            ),
          );
        }
      } catch (e) {
        debugPrint("Erreur lors de la déconnexion : $e");
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_t('logoutError')),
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
    return ValueListenableBuilder<String>(
      valueListenable: appLanguage,
      builder: (context, lang, _) => _buildScaffold(context, lang),
    );
  }

  Widget _buildScaffold(BuildContext context, String lang) {
    return Directionality(
      textDirection: AppI18n.textDirectionOf(lang),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, dynamic result) async {
          if (didPop) return;

          final controller = _webViewController;
          if (!_hasError &&
              controller != null &&
              await controller.canGoBack()) {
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
              AppI18n.t(lang, 'appTitle'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            actions: [
              PopupMenuButton<String>(
                tooltip: AppI18n.t(lang, 'menuTooltip'),
                icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                onSelected: (value) {
                  if (value == 'privacy') {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PrivacyPolicyScreen(
                          langCode: appLanguage.value,
                          langListenable: appLanguage,
                        ),
                      ),
                    );
                  } else if (value == 'logout') {
                    _handleLogout(context);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'privacy',
                    child: Directionality(
                      textDirection: AppI18n.textDirectionOf(lang),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.privacy_tip_rounded,
                            color: Color(0xFFb45309),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Flexible(child: Text(AppI18n.t(lang, 'menuPrivacy'))),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'logout',
                    child: Directionality(
                      textDirection: AppI18n.textDirectionOf(lang),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.logout_rounded,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Flexible(child: Text(AppI18n.t(lang, 'menuLogout'))),
                        ],
                      ),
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
                // Toujours montée, y compris hors-ligne : la démonter ferait
                // perdre l'état de la page et invalider _webViewController.
                // En cas d'échec de chargement, elle est masquée (Opacity 0)
                // et recouverte par l'écran natif : la page d'erreur du
                // navigateur ne peut donc jamais apparaître.
                Opacity(
                  opacity: _hasError ? 0.0 : 1.0,
                  child: InAppWebView(
                    initialUrlRequest: URLRequest(url: WebUri(_initialUrl)),
                    initialUserScripts: UnmodifiableListView<UserScript>([
                      UserScript(
                        source: _languageBridgeJs,
                        injectionTime:
                            UserScriptInjectionTime.AT_DOCUMENT_START,
                      ),
                      UserScript(
                        source: _youtubeWindowOpenJs,
                        injectionTime:
                            UserScriptInjectionTime.AT_DOCUMENT_START,
                      ),
                    ]),
                    initialSettings: InAppWebViewSettings(
                      javaScriptEnabled: true,
                      domStorageEnabled:
                          true, // Crucial pour les fonctionnalités PWA / cache local
                      databaseEnabled: true,
                      cacheEnabled: true,
                      useShouldOverrideUrlLoading: true,
                      javaScriptCanOpenWindowsAutomatically: true,
                      supportMultipleWindows: true,
                      thirdPartyCookiesEnabled: true,
                      mediaPlaybackRequiresUserGesture: false,
                      // Jamais de contenu non chiffré (HTTP) à l'intérieur d'une
                      // page HTTPS : c'est le réglage sécurisé par défaut d'Android,
                      // rendu explicite ici. Le site est servi intégralement en HTTPS.
                      mixedContentMode:
                          MixedContentMode.MIXED_CONTENT_NEVER_ALLOW,
                      // Pas d'accès file:// depuis/vers l'extérieur : inutile pour du
                      // contenu distant et constitue une faille classique de WebView.
                      allowFileAccessFromFileURLs: false,
                      allowUniversalAccessFromFileURLs: false,
                      // Utilise le cache HTTP standard + Service Workers.
                      // Hors-ligne, le mode passe à LOAD_CACHE_ELSE_NETWORK
                      // (voir _applyCacheMode).
                      cacheMode: _isOffline
                          ? CacheMode.LOAD_CACHE_ELSE_NETWORK
                          : CacheMode.LOAD_DEFAULT,
                      // Android : ne jamais afficher la page d'erreur interne
                      // de la WebView.
                      disableDefaultErrorPage: true,
                      supportZoom: false,
                    ),
                    onWebViewCreated: (controller) {
                      _webViewController = controller;
                      controller.addJavaScriptHandler(
                        handlerName: 'wesleyLangChanged',
                        callback: (arguments) {
                          if (arguments.isNotEmpty) {
                            _applyWebLanguage(arguments.first);
                          }
                          return null;
                        },
                      );
                      controller.addJavaScriptHandler(
                        handlerName: 'openYoutubeExternal',
                        callback: (arguments) async {
                          if (arguments.isNotEmpty) {
                            await _openYoutubeExternally(
                              arguments.first.toString(),
                            );
                          }
                          return null;
                        },
                      );
                      if (_isOffline) {
                        _applyCacheMode(preferCache: true);
                      }
                    },
                    shouldOverrideUrlLoading: (controller, navigationAction) async {
                      final uri = navigationAction.request.url;
                      if (uri == null) {
                        return NavigationActionPolicy.ALLOW;
                      }

                      final String urlString = uri.toString();
                      final String scheme = uri.scheme.toLowerCase();

                      // Autoriser la navigation standard pour http et https,
                      // sauf les liens YouTube de la fenêtre principale :
                      // ils s'ouvrent hors WebView. Les iframes (lecteurs
                      // intégrés) restent dans la page.
                      if (scheme == 'http' || scheme == 'https') {
                        final bool isMainFrame =
                            navigationAction.isForMainFrame;
                        if (shouldOpenYoutubeExternally(
                          uri: uri,
                          isForMainFrame: isMainFrame,
                        )) {
                          await _openYoutubeExternally(urlString);
                          return NavigationActionPolicy.CANCEL;
                        }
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
                        // Les popups YouTube (window.open / target=_blank)
                        // s'ouvrent hors WebView ; on ne charge pas l'URL
                        // dans la page courante.
                        if (isYoutubeUri(url)) {
                          await _openYoutubeExternally(url.toString());
                          return true;
                        }
                        // Rediriger les autres fenêtres popup vers la WebView
                        // principale (paiements, etc.).
                        await controller.loadUrl(
                          urlRequest: URLRequest(url: url),
                        );
                      }
                      return true;
                    },
                    onLoadStart: (controller, url) {
                      _mainFrameFailed = false;
                    },
                    onProgressChanged: (controller, progress) {
                      if (!mounted) return;
                      setState(() {
                        _progress = progress / 100.0;
                      });
                    },
                    onPageCommitVisible: (controller, url) {
                      // Le nouveau contenu est affiché : on peut retirer
                      // l'écran d'erreur sans risque de voir l'ancienne page
                      // d'erreur du navigateur.
                      if (!mounted || _mainFrameFailed) return;
                      if (_hasError) {
                        setState(() {
                          _hasError = false;
                        });
                      }
                    },
                    onLoadStop: (controller, url) async {
                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                          if (!_mainFrameFailed) {
                            _hasError = false;
                          }
                        });
                      }
                      await _syncLanguageFromWeb();
                      await _injectYoutubeWindowOpenBridge(controller);
                    },
                    onUpdateVisitedHistory: (controller, url, isReload) {
                      // Navigation interne (SPA) : resynchroniser la langue
                      // et le pont d'ouverture YouTube.
                      _syncLanguageFromWeb();
                      _injectYoutubeWindowOpenBridge(controller);
                    },
                    onReceivedError: (controller, request, error) {
                      final isMainFrame = request.isForMainFrame ?? true;
                      final urlString = request.url.toString();
                      // Une navigation annulée (lien externe, redirection
                      // interceptée…) n'est pas un échec de chargement.
                      if (error.type == WebResourceErrorType.CANCELLED) {
                        return;
                      }
                      if (isMainFrame && _isWebUrl(urlString)) {
                        _onMainFrameFailed();
                      }
                    },
                    onReceivedHttpError: (controller, request, errorResponse) {
                      final isMainFrame = request.isForMainFrame ?? true;
                      final urlString = request.url.toString();
                      final int status = errorResponse.statusCode ?? 0;
                      // Erreur serveur (5xx) sur la page principale.
                      if (isMainFrame &&
                          _isWebUrl(urlString) &&
                          status >= 500) {
                        _onMainFrameFailed();
                      }
                    },
                  ),
                ),

                // 2. Écran de chargement initial (Splash Loader)
                if (_isLoading && !_hasError)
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
                              Icons
                                  .church_rounded, // Icône église/foi appropriée
                              size: 48,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            AppI18n.t(lang, 'appTitle'),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppI18n.t(lang, 'librarySubtitle'),
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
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

                // 3. Écran Hors-ligne Premium (natif, traduit)
                if (_hasError)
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
                            AppI18n.t(lang, 'offlineTitle'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppI18n.t(lang, 'offlineMessage'),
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
                              AppI18n.t(lang, 'retry'),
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
      ),
    );
  }
}
