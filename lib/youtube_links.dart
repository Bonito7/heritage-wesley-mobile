/// Détection des liens YouTube à ouvrir hors de la WebView.
///
/// On ne se fie qu'à l'hôte de l'URL (égalité exacte ou sous-domaine), jamais
/// à une recherche de sous-chaîne : `notyoutube.com` ou une query contenant
/// `youtube.com` ne doivent pas être traités comme YouTube.
library;

/// Hôtes YouTube reconnus, y compris leurs sous-domaines
/// (`www`, `m`, `music`, etc.).
const List<String> kYoutubeHosts = <String>[
  'youtube.com',
  'youtu.be',
  // Hôte d'intégration « confidentialité renforcée » utilisé par les lecteurs.
  'youtube-nocookie.com',
];

/// `true` si [host] est un hôte YouTube réel (exact ou sous-domaine).
bool isYoutubeHost(String? host) {
  if (host == null) return false;
  var normalized = host.trim().toLowerCase();
  if (normalized.isEmpty) return false;
  // Un nom DNS peut se terminer par un point (forme absolue).
  if (normalized.endsWith('.')) {
    normalized = normalized.substring(0, normalized.length - 1);
  }
  for (final domain in kYoutubeHosts) {
    if (normalized == domain || normalized.endsWith('.$domain')) {
      return true;
    }
  }
  return false;
}

/// `true` si [uri] est une URL http(s) dont l'hôte est YouTube.
bool isYoutubeUri(Uri? uri) {
  if (uri == null) return false;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return false;
  return isYoutubeHost(uri.host);
}

/// Variante à partir d'une chaîne éventuellement mal formée.
bool isYoutubeUrl(String? url) {
  if (url == null) return false;
  final trimmed = url.trim();
  if (trimmed.isEmpty) return false;
  final uri = Uri.tryParse(trimmed);
  return isYoutubeUri(uri);
}

/// Décide si une navigation WebView doit ouvrir YouTube à l'extérieur.
///
/// Les lecteurs intégrés chargent YouTube dans une iframe : [isForMainFrame]
/// est alors `false` et la lecture doit rester dans la page.
bool shouldOpenYoutubeExternally({
  required Uri? uri,
  required bool isForMainFrame,
}) {
  if (!isForMainFrame) return false;
  return isYoutubeUri(uri);
}
