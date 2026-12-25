import 'package:flutter/widgets.dart';

/// Traductions de l'interface native Flutter de « Famille Wesley ».
///
/// 20 langues prises en charge, identiques à celles proposées par
/// l'application web. Le français est la langue par défaut et de repli.
class AppI18n {
  AppI18n._();

  /// Langue par défaut et de repli.
  static const String defaultLanguage = 'fr';

  /// Codes ISO 639-1 des 20 langues prises en charge.
  static const List<String> supportedLanguages = <String>[
    'fr',
    'en',
    'es',
    'pt',
    'de',
    'it',
    'sw',
    'ru',
    'ar',
    'zh',
    'ja',
    'ko',
    'tr',
    'pl',
    'hi',
    'vi',
    'id',
    'sv',
    'ro',
    'el',
  ];

  /// Normalise un code de langue (ex. « pt-BR », « zh_CN », « EN ») et
  /// renvoie `null` s'il ne correspond à aucune langue prise en charge.
  static String? normalize(String? code) {
    if (code == null) return null;
    var c = code.trim().toLowerCase();
    if (c.isEmpty || c == 'null') return null;
    final sep = c.indexOf(RegExp('[-_]'));
    if (sep > 0) c = c.substring(0, sep);
    return supportedLanguages.contains(c) ? c : null;
  }

  /// Renvoie un code pris en charge, ou [defaultLanguage] à défaut.
  static String resolve(String? code) => normalize(code) ?? defaultLanguage;

  /// Sens d'écriture : droite-à-gauche pour l'arabe, gauche-à-droite sinon.
  static TextDirection textDirectionOf(String code) =>
      resolve(code) == 'ar' ? TextDirection.rtl : TextDirection.ltr;

  /// Traduit [key] dans la langue [code] (repli : français, puis la clé).
  static String t(String code, String key) {
    final lang = resolve(code);
    return _strings[lang]?[key] ?? _strings[defaultLanguage]?[key] ?? key;
  }

  static const Map<String, Map<String, String>>
  _strings = <String, Map<String, String>>{
    'fr': <String, String>{
      'appTitle': 'Famille Wesley',
      'librarySubtitle': 'Bibliothèque méthodiste',
      'menuTooltip': 'Menu',
      'menuPrivacy': 'Règles de confidentialité',
      'menuLogout': 'Déconnexion',
      'logoutTitle': 'Déconnexion',
      'logoutMessage':
          'Êtes-vous sûr de vouloir vous déconnecter de l\'application ?',
      'cancel': 'Annuler',
      'logoutConfirm': 'Se déconnecter',
      'logoutSuccess': 'Déconnexion réussie',
      'logoutError': 'Erreur lors de la déconnexion',
      'offlineTitle': 'Connexion perdue',
      'offlineMessage':
          'Veuillez vérifier votre connexion Internet pour consulter les dernières biographies, sermons et cantiques.',
      'retry': 'Réessayer',
      'privacyTitle': 'Politique de confidentialité',
      'backTooltip': 'Retour',
      'lastUpdated': 'Dernière mise à jour : Juillet 2025',
      'footer':
          '© 2025 Famille Wesley — Application dédiée à la tradition méthodiste wesleyenne.',
      's1Title': '1. Introduction',
      's1Content':
          'Bienvenue dans l\'application "Famille Wesley". Nous respectons votre vie privée et nous nous engageons à protéger vos données personnelles. Cette politique de confidentialité vous informe sur la façon dont nous traitons vos données lorsque vous utilisez notre application mobile.',
      's2Title': '2. Responsable du traitement',
      's2Content':
          'L\'application "Famille Wesley" est gérée dans le cadre d\'un projet familial à but non commercial, dédié à la diffusion de biographies, sermons et cantiques de tradition méthodiste wesleyenne.',
      's3Title': '3. Données collectées',
      's3Content':
          'Notre application ne collecte aucune donnée personnelle directement. L\'application fonctionne principalement comme un navigateur web intégré (WebView) qui charge le site heritage-wesley.netlify.app.\n\nLes seules données techniques pouvant être générées sont :\n• Les journaux de diagnostic en cas d\'erreur réseau (non transmis)\n• L\'état de la connectivité réseau (vérification locale uniquement)',
      's4Title': '4. Connectivité réseau',
      's4Content':
          'L\'application vérifie l\'état de votre connexion Internet uniquement pour vous informer lorsque vous êtes hors ligne et pour recharger automatiquement le contenu lorsque la connexion est rétablie. Ces vérifications sont effectuées localement sur votre appareil et aucune donnée de connexion n\'est transmise à des serveurs externes.',
      's5Title': '5. Contenu web et cookies',
      's5Content':
          'Le contenu affiché dans l\'application provient du site web externe heritage-wesley.netlify.app. Ce site peut utiliser des cookies ou des technologies de stockage local (LocalStorage) pour améliorer l\'expérience de navigation. Nous vous invitons à consulter la politique de confidentialité de Netlify pour plus d\'informations sur leur gestion des données.',
      's6Title': '6. Sécurité des données',
      's6Content':
          'Nous prenons au sérieux la sécurité de vos informations. L\'application utilise des connexions HTTPS pour charger le contenu web. Aucune donnée personnelle n\'est stockée sur nos serveurs, car nous n\'en possédons pas dans le cadre de cette application.',
      's7Title': '7. Protection des mineurs',
      's7Content':
          'Notre application est destinée à un public général souhaitant s\'informer sur la tradition méthodiste et wesleyenne. Nous ne collectons sciemment aucune donnée provenant d\'enfants de moins de 13 ans.',
      's8Title': '8. Modifications de cette politique',
      's8Content':
          'Nous nous réservons le droit de modifier cette politique de confidentialité à tout moment. En cas de modification substantielle, la date de "dernière mise à jour" en haut de ce document sera actualisée. Nous vous encourageons à consulter régulièrement cette politique.',
      's9Title': '9. Nous contacter',
      's9Content':
          'Si vous avez des questions concernant cette politique de confidentialité ou le traitement de vos données, vous pouvez nous contacter via le site web : heritage-wesley.netlify.app',
    },
    'en': <String, String>{
      'appTitle': 'Wesley Family',
      'librarySubtitle': 'Methodist library',
      'menuTooltip': 'Menu',
      'menuPrivacy': 'Privacy rules',
      'menuLogout': 'Log out',
      'logoutTitle': 'Log out',
      'logoutMessage': 'Are you sure you want to log out of the application?',
      'cancel': 'Cancel',
      'logoutConfirm': 'Log out',
      'logoutSuccess': 'Logged out successfully',
      'logoutError': 'Error while logging out',
      'offlineTitle': 'Connection lost',
      'offlineMessage':
          'Please check your Internet connection to view the latest biographies, sermons and hymns.',
      'retry': 'Retry',
      'privacyTitle': 'Privacy policy',
      'backTooltip': 'Back',
      'lastUpdated': 'Last updated: July 2025',
      'footer':
          '© 2025 Wesley Family — An app dedicated to the Wesleyan Methodist tradition.',
      's1Title': '1. Introduction',
      's1Content':
          'Welcome to the "Wesley Family" app. We respect your privacy and are committed to protecting your personal data. This privacy policy informs you about how we process your data when you use our mobile application.',
      's2Title': '2. Data controller',
      's2Content':
          'The "Wesley Family" app is run as a non-commercial family project dedicated to sharing biographies, sermons and hymns from the Wesleyan Methodist tradition.',
      's3Title': '3. Data collected',
      's3Content':
          'Our app does not collect any personal data directly. The app mainly works as a built-in web browser (WebView) that loads the site heritage-wesley.netlify.app.\n\nThe only technical data that may be generated are:\n• Diagnostic logs in case of a network error (not transmitted)\n• The network connectivity status (checked locally only)',
      's4Title': '4. Network connectivity',
      's4Content':
          'The app checks the status of your Internet connection only to let you know when you are offline and to automatically reload the content when the connection is restored. These checks are performed locally on your device and no connection data is sent to external servers.',
      's5Title': '5. Web content and cookies',
      's5Content':
          'The content displayed in the app comes from the external website heritage-wesley.netlify.app. This site may use cookies or local storage technologies (LocalStorage) to improve the browsing experience. We invite you to read Netlify\'s privacy policy for more information about how they handle data.',
      's6Title': '6. Data security',
      's6Content':
          'We take the security of your information seriously. The app uses HTTPS connections to load web content. No personal data is stored on our servers, as we do not have any for this application.',
      's7Title': '7. Protection of minors',
      's7Content':
          'Our app is intended for a general audience wishing to learn about the Methodist and Wesleyan tradition. We do not knowingly collect any data from children under the age of 13.',
      's8Title': '8. Changes to this policy',
      's8Content':
          'We reserve the right to modify this privacy policy at any time. In the event of a substantial change, the "last updated" date at the top of this document will be revised. We encourage you to review this policy regularly.',
      's9Title': '9. Contact us',
      's9Content':
          'If you have any questions about this privacy policy or the processing of your data, you can contact us via the website: heritage-wesley.netlify.app',
    },
    'es': <String, String>{
      'appTitle': 'Familia Wesley',
      'librarySubtitle': 'Biblioteca metodista',
      'menuTooltip': 'Menú',
      'menuPrivacy': 'Normas de privacidad',
      'menuLogout': 'Cerrar sesión',
      'logoutTitle': 'Cerrar sesión',
      'logoutMessage': '¿Seguro que quieres cerrar sesión en la aplicación?',
      'cancel': 'Cancelar',
      'logoutConfirm': 'Cerrar sesión',
      'logoutSuccess': 'Sesión cerrada correctamente',
      'logoutError': 'Error al cerrar sesión',
      'offlineTitle': 'Conexión perdida',
      'offlineMessage':
          'Comprueba tu conexión a Internet para consultar las últimas biografías, sermones e himnos.',
      'retry': 'Reintentar',
      'privacyTitle': 'Política de privacidad',
      'backTooltip': 'Volver',
      'lastUpdated': 'Última actualización: julio de 2025',
      'footer':
          '© 2025 Familia Wesley — Aplicación dedicada a la tradición metodista wesleyana.',
      's1Title': '1. Introducción',
      's1Content':
          'Bienvenido a la aplicación "Familia Wesley". Respetamos tu privacidad y nos comprometemos a proteger tus datos personales. Esta política de privacidad te informa sobre cómo tratamos tus datos cuando utilizas nuestra aplicación móvil.',
      's2Title': '2. Responsable del tratamiento',
      's2Content':
          'La aplicación "Familia Wesley" se gestiona en el marco de un proyecto familiar sin ánimo de lucro, dedicado a la difusión de biografías, sermones e himnos de la tradición metodista wesleyana.',
      's3Title': '3. Datos recopilados',
      's3Content':
          'Nuestra aplicación no recopila ningún dato personal directamente. La aplicación funciona principalmente como un navegador web integrado (WebView) que carga el sitio heritage-wesley.netlify.app.\n\nLos únicos datos técnicos que pueden generarse son:\n• Los registros de diagnóstico en caso de error de red (no se transmiten)\n• El estado de la conectividad de red (solo comprobación local)',
      's4Title': '4. Conectividad de red',
      's4Content':
          'La aplicación comprueba el estado de tu conexión a Internet únicamente para avisarte cuando estás sin conexión y para recargar automáticamente el contenido cuando se restablece la conexión. Estas comprobaciones se realizan localmente en tu dispositivo y no se transmite ningún dato de conexión a servidores externos.',
      's5Title': '5. Contenido web y cookies',
      's5Content':
          'El contenido mostrado en la aplicación procede del sitio web externo heritage-wesley.netlify.app. Este sitio puede utilizar cookies o tecnologías de almacenamiento local (LocalStorage) para mejorar la experiencia de navegación. Te invitamos a consultar la política de privacidad de Netlify para obtener más información sobre su gestión de datos.',
      's6Title': '6. Seguridad de los datos',
      's6Content':
          'Nos tomamos muy en serio la seguridad de tu información. La aplicación utiliza conexiones HTTPS para cargar el contenido web. No se almacena ningún dato personal en nuestros servidores, ya que no disponemos de ellos en el marco de esta aplicación.',
      's7Title': '7. Protección de menores',
      's7Content':
          'Nuestra aplicación está dirigida a un público general que desea informarse sobre la tradición metodista y wesleyana. No recopilamos a sabiendas ningún dato de niños menores de 13 años.',
      's8Title': '8. Modificaciones de esta política',
      's8Content':
          'Nos reservamos el derecho de modificar esta política de privacidad en cualquier momento. En caso de modificación sustancial, se actualizará la fecha de "última actualización" que figura en la parte superior de este documento. Te animamos a consultar esta política con regularidad.',
      's9Title': '9. Contacto',
      's9Content':
          'Si tienes preguntas sobre esta política de privacidad o el tratamiento de tus datos, puedes contactarnos a través del sitio web: heritage-wesley.netlify.app',
    },
    'pt': <String, String>{
      'appTitle': 'Família Wesley',
      'librarySubtitle': 'Biblioteca metodista',
      'menuTooltip': 'Menu',
      'menuPrivacy': 'Regras de privacidade',
      'menuLogout': 'Sair',
      'logoutTitle': 'Sair',
      'logoutMessage': 'Tem certeza de que deseja sair do aplicativo?',
      'cancel': 'Cancelar',
      'logoutConfirm': 'Sair',
      'logoutSuccess': 'Você saiu com sucesso',
      'logoutError': 'Erro ao sair',
      'offlineTitle': 'Conexão perdida',
      'offlineMessage':
          'Verifique sua conexão com a Internet para consultar as últimas biografias, sermões e hinos.',
      'retry': 'Tentar novamente',
      'privacyTitle': 'Política de privacidade',
      'backTooltip': 'Voltar',
      'lastUpdated': 'Última atualização: julho de 2025',
      'footer':
          '© 2025 Família Wesley — Aplicativo dedicado à tradição metodista wesleyana.',
      's1Title': '1. Introdução',
      's1Content':
          'Bem-vindo ao aplicativo "Família Wesley". Respeitamos sua privacidade e estamos comprometidos em proteger seus dados pessoais. Esta política de privacidade informa como tratamos seus dados quando você usa nosso aplicativo móvel.',
      's2Title': '2. Responsável pelo tratamento',
      's2Content':
          'O aplicativo "Família Wesley" é gerido no âmbito de um projeto familiar sem fins comerciais, dedicado à divulgação de biografias, sermões e hinos da tradição metodista wesleyana.',
      's3Title': '3. Dados coletados',
      's3Content':
          'Nosso aplicativo não coleta nenhum dado pessoal diretamente. O aplicativo funciona principalmente como um navegador web integrado (WebView) que carrega o site heritage-wesley.netlify.app.\n\nOs únicos dados técnicos que podem ser gerados são:\n• Os registros de diagnóstico em caso de erro de rede (não transmitidos)\n• O estado da conectividade de rede (verificação apenas local)',
      's4Title': '4. Conectividade de rede',
      's4Content':
          'O aplicativo verifica o estado da sua conexão com a Internet apenas para informar quando você está offline e para recarregar automaticamente o conteúdo quando a conexão é restabelecida. Essas verificações são feitas localmente no seu dispositivo e nenhum dado de conexão é transmitido a servidores externos.',
      's5Title': '5. Conteúdo web e cookies',
      's5Content':
          'O conteúdo exibido no aplicativo vem do site externo heritage-wesley.netlify.app. Esse site pode usar cookies ou tecnologias de armazenamento local (LocalStorage) para melhorar a experiência de navegação. Convidamos você a consultar a política de privacidade da Netlify para mais informações sobre como eles tratam os dados.',
      's6Title': '6. Segurança dos dados',
      's6Content':
          'Levamos a sério a segurança das suas informações. O aplicativo usa conexões HTTPS para carregar o conteúdo web. Nenhum dado pessoal é armazenado em nossos servidores, pois não possuímos servidores no âmbito deste aplicativo.',
      's7Title': '7. Proteção de menores',
      's7Content':
          'Nosso aplicativo destina-se a um público geral que deseja conhecer a tradição metodista e wesleyana. Não coletamos intencionalmente nenhum dado de crianças menores de 13 anos.',
      's8Title': '8. Alterações nesta política',
      's8Content':
          'Reservamo-nos o direito de modificar esta política de privacidade a qualquer momento. Em caso de alteração substancial, a data de "última atualização" no topo deste documento será atualizada. Incentivamos você a consultar esta política regularmente.',
      's9Title': '9. Fale conosco',
      's9Content':
          'Se você tiver dúvidas sobre esta política de privacidade ou sobre o tratamento dos seus dados, pode entrar em contato conosco pelo site: heritage-wesley.netlify.app',
    },
    'de': <String, String>{
      'appTitle': 'Familie Wesley',
      'librarySubtitle': 'Methodistische Bibliothek',
      'menuTooltip': 'Menü',
      'menuPrivacy': 'Datenschutzbestimmungen',
      'menuLogout': 'Abmelden',
      'logoutTitle': 'Abmelden',
      'logoutMessage': 'Möchten Sie sich wirklich von der App abmelden?',
      'cancel': 'Abbrechen',
      'logoutConfirm': 'Abmelden',
      'logoutSuccess': 'Erfolgreich abgemeldet',
      'logoutError': 'Fehler beim Abmelden',
      'offlineTitle': 'Verbindung verloren',
      'offlineMessage':
          'Bitte überprüfen Sie Ihre Internetverbindung, um die neuesten Biografien, Predigten und Kirchenlieder anzusehen.',
      'retry': 'Erneut versuchen',
      'privacyTitle': 'Datenschutzerklärung',
      'backTooltip': 'Zurück',
      'lastUpdated': 'Zuletzt aktualisiert: Juli 2025',
      'footer':
          '© 2025 Familie Wesley — Eine App, die der wesleyanisch-methodistischen Tradition gewidmet ist.',
      's1Title': '1. Einleitung',
      's1Content':
          'Willkommen in der App "Familie Wesley". Wir respektieren Ihre Privatsphäre und verpflichten uns, Ihre personenbezogenen Daten zu schützen. Diese Datenschutzerklärung informiert Sie darüber, wie wir Ihre Daten verarbeiten, wenn Sie unsere mobile App nutzen.',
      's2Title': '2. Verantwortlicher',
      's2Content':
          'Die App "Familie Wesley" wird im Rahmen eines nicht kommerziellen Familienprojekts betrieben, das der Verbreitung von Biografien, Predigten und Kirchenliedern der wesleyanisch-methodistischen Tradition gewidmet ist.',
      's3Title': '3. Erhobene Daten',
      's3Content':
          'Unsere App erhebt keine personenbezogenen Daten direkt. Die App funktioniert hauptsächlich als integrierter Webbrowser (WebView), der die Website heritage-wesley.netlify.app lädt.\n\nDie einzigen technischen Daten, die entstehen können, sind:\n• Diagnoseprotokolle bei einem Netzwerkfehler (werden nicht übermittelt)\n• Der Status der Netzwerkverbindung (nur lokale Prüfung)',
      's4Title': '4. Netzwerkverbindung',
      's4Content':
          'Die App prüft den Status Ihrer Internetverbindung nur, um Sie zu informieren, wenn Sie offline sind, und um die Inhalte automatisch neu zu laden, wenn die Verbindung wiederhergestellt ist. Diese Prüfungen erfolgen lokal auf Ihrem Gerät, und es werden keine Verbindungsdaten an externe Server übermittelt.',
      's5Title': '5. Webinhalte und Cookies',
      's5Content':
          'Die in der App angezeigten Inhalte stammen von der externen Website heritage-wesley.netlify.app. Diese Website kann Cookies oder lokale Speichertechnologien (LocalStorage) verwenden, um das Nutzungserlebnis zu verbessern. Wir empfehlen Ihnen, die Datenschutzerklärung von Netlify zu lesen, um mehr über deren Umgang mit Daten zu erfahren.',
      's6Title': '6. Datensicherheit',
      's6Content':
          'Wir nehmen die Sicherheit Ihrer Informationen ernst. Die App verwendet HTTPS-Verbindungen zum Laden der Webinhalte. Auf unseren Servern werden keine personenbezogenen Daten gespeichert, da wir im Rahmen dieser App keine besitzen.',
      's7Title': '7. Schutz Minderjähriger',
      's7Content':
          'Unsere App richtet sich an ein allgemeines Publikum, das sich über die methodistische und wesleyanische Tradition informieren möchte. Wir erheben wissentlich keine Daten von Kindern unter 13 Jahren.',
      's8Title': '8. Änderungen dieser Erklärung',
      's8Content':
          'Wir behalten uns das Recht vor, diese Datenschutzerklärung jederzeit zu ändern. Bei wesentlichen Änderungen wird das Datum "Zuletzt aktualisiert" oben in diesem Dokument angepasst. Wir empfehlen Ihnen, diese Erklärung regelmäßig zu lesen.',
      's9Title': '9. Kontakt',
      's9Content':
          'Wenn Sie Fragen zu dieser Datenschutzerklärung oder zur Verarbeitung Ihrer Daten haben, können Sie uns über die Website kontaktieren: heritage-wesley.netlify.app',
    },
    'it': <String, String>{
      'appTitle': 'Famiglia Wesley',
      'librarySubtitle': 'Biblioteca metodista',
      'menuTooltip': 'Menu',
      'menuPrivacy': 'Norme sulla privacy',
      'menuLogout': 'Disconnetti',
      'logoutTitle': 'Disconnessione',
      'logoutMessage':
          'Sei sicuro di volerti disconnettere dall\'applicazione?',
      'cancel': 'Annulla',
      'logoutConfirm': 'Disconnetti',
      'logoutSuccess': 'Disconnessione riuscita',
      'logoutError': 'Errore durante la disconnessione',
      'offlineTitle': 'Connessione persa',
      'offlineMessage':
          'Controlla la tua connessione Internet per consultare le ultime biografie, i sermoni e gli inni.',
      'retry': 'Riprova',
      'privacyTitle': 'Informativa sulla privacy',
      'backTooltip': 'Indietro',
      'lastUpdated': 'Ultimo aggiornamento: luglio 2025',
      'footer':
          '© 2025 Famiglia Wesley — Applicazione dedicata alla tradizione metodista wesleyana.',
      's1Title': '1. Introduzione',
      's1Content':
          'Benvenuto nell\'applicazione "Famiglia Wesley". Rispettiamo la tua privacy e ci impegniamo a proteggere i tuoi dati personali. Questa informativa sulla privacy ti spiega come trattiamo i tuoi dati quando utilizzi la nostra applicazione mobile.',
      's2Title': '2. Titolare del trattamento',
      's2Content':
          'L\'applicazione "Famiglia Wesley" è gestita nell\'ambito di un progetto familiare senza scopo commerciale, dedicato alla diffusione di biografie, sermoni e inni della tradizione metodista wesleyana.',
      's3Title': '3. Dati raccolti',
      's3Content':
          'La nostra applicazione non raccoglie direttamente alcun dato personale. L\'applicazione funziona principalmente come un browser web integrato (WebView) che carica il sito heritage-wesley.netlify.app.\n\nGli unici dati tecnici che possono essere generati sono:\n• I registri di diagnostica in caso di errore di rete (non trasmessi)\n• Lo stato della connettività di rete (solo verifica locale)',
      's4Title': '4. Connettività di rete',
      's4Content':
          'L\'applicazione verifica lo stato della tua connessione Internet solo per informarti quando sei offline e per ricaricare automaticamente i contenuti quando la connessione viene ripristinata. Queste verifiche vengono effettuate localmente sul tuo dispositivo e nessun dato di connessione viene trasmesso a server esterni.',
      's5Title': '5. Contenuti web e cookie',
      's5Content':
          'I contenuti visualizzati nell\'applicazione provengono dal sito web esterno heritage-wesley.netlify.app. Questo sito può utilizzare cookie o tecnologie di archiviazione locale (LocalStorage) per migliorare l\'esperienza di navigazione. Ti invitiamo a consultare l\'informativa sulla privacy di Netlify per maggiori informazioni sulla loro gestione dei dati.',
      's6Title': '6. Sicurezza dei dati',
      's6Content':
          'Prendiamo sul serio la sicurezza delle tue informazioni. L\'applicazione utilizza connessioni HTTPS per caricare i contenuti web. Nessun dato personale viene memorizzato sui nostri server, poiché non ne possediamo nell\'ambito di questa applicazione.',
      's7Title': '7. Protezione dei minori',
      's7Content':
          'La nostra applicazione è destinata a un pubblico generale che desidera informarsi sulla tradizione metodista e wesleyana. Non raccogliamo consapevolmente alcun dato di bambini di età inferiore a 13 anni.',
      's8Title': '8. Modifiche a questa informativa',
      's8Content':
          'Ci riserviamo il diritto di modificare questa informativa sulla privacy in qualsiasi momento. In caso di modifica sostanziale, la data di "ultimo aggiornamento" in alto in questo documento verrà aggiornata. Ti invitiamo a consultare regolarmente questa informativa.',
      's9Title': '9. Contattaci',
      's9Content':
          'Se hai domande su questa informativa sulla privacy o sul trattamento dei tuoi dati, puoi contattarci tramite il sito web: heritage-wesley.netlify.app',
    },
    'sw': <String, String>{
      'appTitle': 'Familia ya Wesley',
      'librarySubtitle': 'Maktaba ya Kimethodisti',
      'menuTooltip': 'Menyu',
      'menuPrivacy': 'Kanuni za faragha',
      'menuLogout': 'Ondoka',
      'logoutTitle': 'Kuondoka',
      'logoutMessage': 'Una uhakika unataka kuondoka kwenye programu?',
      'cancel': 'Ghairi',
      'logoutConfirm': 'Ondoka',
      'logoutSuccess': 'Umeondoka kwa mafanikio',
      'logoutError': 'Hitilafu wakati wa kuondoka',
      'offlineTitle': 'Muunganisho umepotea',
      'offlineMessage':
          'Tafadhali angalia muunganisho wako wa Intaneti ili kuona wasifu, mahubiri na nyimbo za hivi karibuni.',
      'retry': 'Jaribu tena',
      'privacyTitle': 'Sera ya faragha',
      'backTooltip': 'Rudi',
      'lastUpdated': 'Ilisasishwa mwisho: Julai 2025',
      'footer':
          '© 2025 Familia ya Wesley — Programu iliyojitolea kwa mapokeo ya Kimethodisti ya Kiwesley.',
      's1Title': '1. Utangulizi',
      's1Content':
          'Karibu kwenye programu "Familia ya Wesley". Tunaheshimu faragha yako na tumejitolea kulinda data yako binafsi. Sera hii ya faragha inakufahamisha jinsi tunavyoshughulikia data yako unapotumia programu yetu ya simu.',
      's2Title': '2. Msimamizi wa data',
      's2Content':
          'Programu "Familia ya Wesley" inaendeshwa kama mradi wa kifamilia usio wa kibiashara, uliojitolea kueneza wasifu, mahubiri na nyimbo za mapokeo ya Kimethodisti ya Kiwesley.',
      's3Title': '3. Data inayokusanywa',
      's3Content':
          'Programu yetu haikusanyi data yoyote binafsi moja kwa moja. Programu hufanya kazi hasa kama kivinjari cha wavuti kilichojengewa ndani (WebView) kinachopakia tovuti heritage-wesley.netlify.app.\n\nData pekee za kiufundi zinazoweza kuzalishwa ni:\n• Kumbukumbu za uchunguzi endapo kutatokea hitilafu ya mtandao (hazitumwi)\n• Hali ya muunganisho wa mtandao (hukaguliwa kwenye kifaa pekee)',
      's4Title': '4. Muunganisho wa mtandao',
      's4Content':
          'Programu hukagua hali ya muunganisho wako wa Intaneti ili kukufahamisha tu unapokuwa nje ya mtandao na kupakia upya maudhui kiotomatiki muunganisho unaporejea. Ukaguzi huu hufanyika kwenye kifaa chako na hakuna data ya muunganisho inayotumwa kwa seva za nje.',
      's5Title': '5. Maudhui ya wavuti na vidakuzi',
      's5Content':
          'Maudhui yanayoonyeshwa kwenye programu yanatoka kwenye tovuti ya nje heritage-wesley.netlify.app. Tovuti hii inaweza kutumia vidakuzi au teknolojia za hifadhi ya ndani (LocalStorage) ili kuboresha hali ya kuvinjari. Tunakualika kusoma sera ya faragha ya Netlify kwa maelezo zaidi kuhusu jinsi wanavyoshughulikia data.',
      's6Title': '6. Usalama wa data',
      's6Content':
          'Tunachukulia kwa uzito usalama wa taarifa zako. Programu hutumia miunganisho ya HTTPS kupakia maudhui ya wavuti. Hakuna data binafsi inayohifadhiwa kwenye seva zetu, kwa kuwa hatuna seva katika mradi huu.',
      's7Title': '7. Ulinzi wa watoto',
      's7Content':
          'Programu yetu imekusudiwa kwa hadhira ya jumla inayotaka kujifunza kuhusu mapokeo ya Kimethodisti na Kiwesley. Hatukusanyi kwa makusudi data yoyote kutoka kwa watoto walio chini ya umri wa miaka 13.',
      's8Title': '8. Mabadiliko ya sera hii',
      's8Content':
          'Tunahifadhi haki ya kubadilisha sera hii ya faragha wakati wowote. Endapo kutatokea mabadiliko makubwa, tarehe ya "ilisasishwa mwisho" iliyo juu ya hati hii itasasishwa. Tunakuhimiza kupitia sera hii mara kwa mara.',
      's9Title': '9. Wasiliana nasi',
      's9Content':
          'Ikiwa una maswali kuhusu sera hii ya faragha au ushughulikiaji wa data yako, unaweza kuwasiliana nasi kupitia tovuti: heritage-wesley.netlify.app',
    },
    'ru': <String, String>{
      'appTitle': 'Семья Уэсли',
      'librarySubtitle': 'Методистская библиотека',
      'menuTooltip': 'Меню',
      'menuPrivacy': 'Правила конфиденциальности',
      'menuLogout': 'Выйти',
      'logoutTitle': 'Выход',
      'logoutMessage': 'Вы уверены, что хотите выйти из приложения?',
      'cancel': 'Отмена',
      'logoutConfirm': 'Выйти',
      'logoutSuccess': 'Вы успешно вышли',
      'logoutError': 'Ошибка при выходе',
      'offlineTitle': 'Соединение потеряно',
      'offlineMessage':
          'Проверьте подключение к Интернету, чтобы ознакомиться с последними биографиями, проповедями и гимнами.',
      'retry': 'Повторить',
      'privacyTitle': 'Политика конфиденциальности',
      'backTooltip': 'Назад',
      'lastUpdated': 'Последнее обновление: июль 2025',
      'footer':
          '© 2025 Семья Уэсли — Приложение, посвящённое уэслианской методистской традиции.',
      's1Title': '1. Введение',
      's1Content':
          'Добро пожаловать в приложение «Семья Уэсли». Мы уважаем вашу конфиденциальность и обязуемся защищать ваши персональные данные. Эта политика конфиденциальности рассказывает о том, как мы обрабатываем ваши данные при использовании нашего мобильного приложения.',
      's2Title': '2. Оператор данных',
      's2Content':
          'Приложение «Семья Уэсли» ведётся в рамках некоммерческого семейного проекта, посвящённого распространению биографий, проповедей и гимнов уэслианской методистской традиции.',
      's3Title': '3. Собираемые данные',
      's3Content':
          'Наше приложение не собирает персональные данные напрямую. Приложение работает в основном как встроенный веб-браузер (WebView), который загружает сайт heritage-wesley.netlify.app.\n\nЕдинственные технические данные, которые могут создаваться:\n• Диагностические журналы при сетевой ошибке (не передаются)\n• Состояние сетевого подключения (проверяется только локально)',
      's4Title': '4. Сетевое подключение',
      's4Content':
          'Приложение проверяет состояние вашего интернет-подключения только для того, чтобы сообщить вам, когда вы не в сети, и автоматически перезагрузить содержимое после восстановления соединения. Эти проверки выполняются локально на вашем устройстве, и никакие данные о подключении не передаются на внешние серверы.',
      's5Title': '5. Веб-контент и файлы cookie',
      's5Content':
          'Содержимое, отображаемое в приложении, поступает с внешнего веб-сайта heritage-wesley.netlify.app. Этот сайт может использовать файлы cookie или технологии локального хранения (LocalStorage) для улучшения работы. Рекомендуем ознакомиться с политикой конфиденциальности Netlify, чтобы узнать больше о том, как они обрабатывают данные.',
      's6Title': '6. Безопасность данных',
      's6Content':
          'Мы серьёзно относимся к безопасности вашей информации. Приложение использует HTTPS-соединения для загрузки веб-контента. Никакие персональные данные не хранятся на наших серверах, поскольку в рамках этого приложения у нас их нет.',
      's7Title': '7. Защита несовершеннолетних',
      's7Content':
          'Наше приложение предназначено для широкой аудитории, желающей узнать о методистской и уэслианской традиции. Мы сознательно не собираем никакие данные детей младше 13 лет.',
      's8Title': '8. Изменения этой политики',
      's8Content':
          'Мы оставляем за собой право изменять эту политику конфиденциальности в любое время. В случае существенных изменений дата «последнего обновления» в верхней части этого документа будет обновлена. Рекомендуем регулярно просматривать эту политику.',
      's9Title': '9. Связаться с нами',
      's9Content':
          'Если у вас есть вопросы об этой политике конфиденциальности или об обработке ваших данных, вы можете связаться с нами через веб-сайт: heritage-wesley.netlify.app',
    },
    'ar': <String, String>{
      'appTitle': 'عائلة ويسلي',
      'librarySubtitle': 'مكتبة ميثودية',
      'menuTooltip': 'القائمة',
      'menuPrivacy': 'قواعد الخصوصية',
      'menuLogout': 'تسجيل الخروج',
      'logoutTitle': 'تسجيل الخروج',
      'logoutMessage': 'هل أنت متأكد من أنك تريد تسجيل الخروج من التطبيق؟',
      'cancel': 'إلغاء',
      'logoutConfirm': 'تسجيل الخروج',
      'logoutSuccess': 'تم تسجيل الخروج بنجاح',
      'logoutError': 'حدث خطأ أثناء تسجيل الخروج',
      'offlineTitle': 'انقطع الاتصال',
      'offlineMessage':
          'يرجى التحقق من اتصالك بالإنترنت للاطلاع على أحدث السير الذاتية والعظات والتراتيل.',
      'retry': 'إعادة المحاولة',
      'privacyTitle': 'سياسة الخصوصية',
      'backTooltip': 'رجوع',
      'lastUpdated': 'آخر تحديث: يوليو 2025',
      'footer': '© 2025 عائلة ويسلي — تطبيق مخصص للتراث الميثودي الويسلي.',
      's1Title': '1. مقدمة',
      's1Content':
          'مرحبًا بك في تطبيق "عائلة ويسلي". نحن نحترم خصوصيتك ونلتزم بحماية بياناتك الشخصية. تُطلعك سياسة الخصوصية هذه على كيفية معالجتنا لبياناتك عند استخدام تطبيقنا على الهاتف المحمول.',
      's2Title': '2. المسؤول عن معالجة البيانات',
      's2Content':
          'يُدار تطبيق "عائلة ويسلي" في إطار مشروع عائلي غير تجاري، مكرّس لنشر السير الذاتية والعظات والتراتيل من التراث الميثودي الويسلي.',
      's3Title': '3. البيانات التي يتم جمعها',
      's3Content':
          'لا يجمع تطبيقنا أي بيانات شخصية بشكل مباشر. يعمل التطبيق بشكل أساسي كمتصفح ويب مدمج (WebView) يحمّل الموقع heritage-wesley.netlify.app.\n\nالبيانات التقنية الوحيدة التي قد يتم إنشاؤها هي:\n• سجلات التشخيص في حالة حدوث خطأ في الشبكة (لا يتم إرسالها)\n• حالة الاتصال بالشبكة (يتم التحقق منها محليًا فقط)',
      's4Title': '4. الاتصال بالشبكة',
      's4Content':
          'يتحقق التطبيق من حالة اتصالك بالإنترنت فقط لإعلامك عندما تكون غير متصل ولإعادة تحميل المحتوى تلقائيًا عند استعادة الاتصال. تتم عمليات التحقق هذه محليًا على جهازك ولا يتم إرسال أي بيانات اتصال إلى خوادم خارجية.',
      's5Title': '5. محتوى الويب وملفات تعريف الارتباط',
      's5Content':
          'يأتي المحتوى المعروض في التطبيق من موقع الويب الخارجي heritage-wesley.netlify.app. قد يستخدم هذا الموقع ملفات تعريف الارتباط أو تقنيات التخزين المحلي (LocalStorage) لتحسين تجربة التصفح. ندعوك للاطلاع على سياسة الخصوصية الخاصة بـ Netlify لمزيد من المعلومات حول كيفية تعاملهم مع البيانات.',
      's6Title': '6. أمان البيانات',
      's6Content':
          'نحن نأخذ أمان معلوماتك على محمل الجد. يستخدم التطبيق اتصالات HTTPS لتحميل محتوى الويب. لا يتم تخزين أي بيانات شخصية على خوادمنا، لأننا لا نملك خوادم في إطار هذا التطبيق.',
      's7Title': '7. حماية القاصرين',
      's7Content':
          'تطبيقنا موجّه لجمهور عام يرغب في التعرف على التراث الميثودي والويسلي. نحن لا نجمع عن قصد أي بيانات من الأطفال دون سن 13 عامًا.',
      's8Title': '8. التعديلات على هذه السياسة',
      's8Content':
          'نحتفظ بالحق في تعديل سياسة الخصوصية هذه في أي وقت. في حالة حدوث تعديل جوهري، سيتم تحديث تاريخ "آخر تحديث" في أعلى هذا المستند. نشجعك على مراجعة هذه السياسة بانتظام.',
      's9Title': '9. اتصل بنا',
      's9Content':
          'إذا كانت لديك أي أسئلة حول سياسة الخصوصية هذه أو معالجة بياناتك، يمكنك التواصل معنا عبر الموقع: heritage-wesley.netlify.app',
    },
    'zh': <String, String>{
      'appTitle': '卫斯理家族',
      'librarySubtitle': '循道宗图书馆',
      'menuTooltip': '菜单',
      'menuPrivacy': '隐私规则',
      'menuLogout': '退出登录',
      'logoutTitle': '退出登录',
      'logoutMessage': '确定要退出登录此应用吗？',
      'cancel': '取消',
      'logoutConfirm': '退出登录',
      'logoutSuccess': '已成功退出登录',
      'logoutError': '退出登录时出错',
      'offlineTitle': '连接已断开',
      'offlineMessage': '请检查您的网络连接，以查看最新的传记、讲道和圣诗。',
      'retry': '重试',
      'privacyTitle': '隐私政策',
      'backTooltip': '返回',
      'lastUpdated': '最后更新：2025年7月',
      'footer': '© 2025 卫斯理家族 — 致力于卫斯理循道宗传统的应用。',
      's1Title': '1. 简介',
      's1Content':
          '欢迎使用“卫斯理家族”应用。我们尊重您的隐私，并致力于保护您的个人数据。本隐私政策向您说明我们在您使用我们的移动应用时如何处理您的数据。',
      's2Title': '2. 数据控制者',
      's2Content': '“卫斯理家族”应用是一个非商业性的家庭项目，致力于传播卫斯理循道宗传统的传记、讲道和圣诗。',
      's3Title': '3. 收集的数据',
      's3Content':
          '我们的应用不会直接收集任何个人数据。该应用主要作为一个内置网页浏览器（WebView）运行，加载网站 heritage-wesley.netlify.app。\n\n可能产生的技术数据仅有：\n• 网络出错时的诊断日志（不会传输）\n• 网络连接状态（仅在本地检查）',
      's4Title': '4. 网络连接',
      's4Content':
          '应用检查您的网络连接状态，仅用于在您离线时通知您，并在连接恢复时自动重新加载内容。这些检查在您的设备本地进行，不会向外部服务器传输任何连接数据。',
      's5Title': '5. 网页内容与 Cookie',
      's5Content':
          '应用中显示的内容来自外部网站 heritage-wesley.netlify.app。该网站可能使用 Cookie 或本地存储技术（LocalStorage）来改善浏览体验。我们建议您查阅 Netlify 的隐私政策，以了解更多关于其数据处理方式的信息。',
      's6Title': '6. 数据安全',
      's6Content':
          '我们非常重视您信息的安全。应用使用 HTTPS 连接加载网页内容。我们的服务器上不存储任何个人数据，因为本应用没有自己的服务器。',
      's7Title': '7. 未成年人保护',
      's7Content': '我们的应用面向希望了解循道宗和卫斯理传统的普通大众。我们不会故意收集 13 岁以下儿童的任何数据。',
      's8Title': '8. 本政策的修改',
      's8Content': '我们保留随时修改本隐私政策的权利。如有重大修改，本文档顶部的“最后更新”日期将会更新。我们建议您定期查阅本政策。',
      's9Title': '9. 联系我们',
      's9Content':
          '如果您对本隐私政策或您数据的处理有任何疑问，可以通过网站与我们联系：heritage-wesley.netlify.app',
    },
    'ja': <String, String>{
      'appTitle': 'ウェスレー家',
      'librarySubtitle': 'メソジスト図書館',
      'menuTooltip': 'メニュー',
      'menuPrivacy': 'プライバシー規約',
      'menuLogout': 'ログアウト',
      'logoutTitle': 'ログアウト',
      'logoutMessage': 'アプリからログアウトしてもよろしいですか？',
      'cancel': 'キャンセル',
      'logoutConfirm': 'ログアウト',
      'logoutSuccess': 'ログアウトしました',
      'logoutError': 'ログアウト中にエラーが発生しました',
      'offlineTitle': '接続が失われました',
      'offlineMessage': '最新の伝記、説教、賛美歌をご覧いただくには、インターネット接続をご確認ください。',
      'retry': '再試行',
      'privacyTitle': 'プライバシーポリシー',
      'backTooltip': '戻る',
      'lastUpdated': '最終更新：2025年7月',
      'footer': '© 2025 ウェスレー家 — ウェスレー派メソジストの伝統に捧げるアプリ。',
      's1Title': '1. はじめに',
      's1Content':
          '「ウェスレー家」アプリへようこそ。私たちはあなたのプライバシーを尊重し、個人データの保護に努めています。このプライバシーポリシーは、モバイルアプリをご利用いただく際に、私たちがあなたのデータをどのように取り扱うかを説明するものです。',
      's2Title': '2. データ管理者',
      's2Content':
          '「ウェスレー家」アプリは、ウェスレー派メソジストの伝統に基づく伝記、説教、賛美歌を広めることを目的とした、非営利の家族プロジェクトとして運営されています。',
      's3Title': '3. 収集するデータ',
      's3Content':
          '当アプリは個人データを直接収集することはありません。アプリは主に、サイト heritage-wesley.netlify.app を読み込む組み込みウェブブラウザ（WebView）として動作します。\n\n生成される可能性のある技術データは次のみです：\n• ネットワークエラー時の診断ログ（送信されません）\n• ネットワーク接続の状態（端末内でのみ確認）',
      's4Title': '4. ネットワーク接続',
      's4Content':
          'アプリは、オフライン時にお知らせし、接続が回復したときにコンテンツを自動的に再読み込みするためだけに、インターネット接続の状態を確認します。これらの確認はお使いの端末内で行われ、接続データが外部サーバーに送信されることはありません。',
      's5Title': '5. ウェブコンテンツと Cookie',
      's5Content':
          'アプリに表示されるコンテンツは、外部ウェブサイト heritage-wesley.netlify.app から提供されます。このサイトは、閲覧体験を向上させるために Cookie やローカルストレージ技術（LocalStorage）を使用する場合があります。データの取り扱いについて詳しくは、Netlify のプライバシーポリシーをご覧ください。',
      's6Title': '6. データの安全性',
      's6Content':
          '私たちはあなたの情報の安全を重視しています。アプリはウェブコンテンツの読み込みに HTTPS 接続を使用します。本アプリではサーバーを保有していないため、私たちのサーバーに個人データが保存されることはありません。',
      's7Title': '7. 未成年者の保護',
      's7Content':
          '当アプリは、メソジストおよびウェスレーの伝統について知りたい一般の方を対象としています。13 歳未満の子どもから意図的にデータを収集することはありません。',
      's8Title': '8. 本ポリシーの変更',
      's8Content':
          '私たちは、このプライバシーポリシーをいつでも変更する権利を留保します。重要な変更があった場合は、この文書の上部にある「最終更新」日が更新されます。このポリシーを定期的にご確認いただくことをお勧めします。',
      's9Title': '9. お問い合わせ',
      's9Content':
          'このプライバシーポリシーまたはあなたのデータの取り扱いについてご質問がある場合は、ウェブサイトからお問い合わせください：heritage-wesley.netlify.app',
    },
    'ko': <String, String>{
      'appTitle': '웨슬리 가족',
      'librarySubtitle': '감리교 도서관',
      'menuTooltip': '메뉴',
      'menuPrivacy': '개인정보 보호 규정',
      'menuLogout': '로그아웃',
      'logoutTitle': '로그아웃',
      'logoutMessage': '앱에서 로그아웃하시겠습니까?',
      'cancel': '취소',
      'logoutConfirm': '로그아웃',
      'logoutSuccess': '로그아웃되었습니다',
      'logoutError': '로그아웃 중 오류가 발생했습니다',
      'offlineTitle': '연결이 끊어졌습니다',
      'offlineMessage': '최신 전기, 설교, 찬송가를 보려면 인터넷 연결을 확인해 주세요.',
      'retry': '다시 시도',
      'privacyTitle': '개인정보 처리방침',
      'backTooltip': '뒤로',
      'lastUpdated': '최종 업데이트: 2025년 7월',
      'footer': '© 2025 웨슬리 가족 — 웨슬리안 감리교 전통을 위한 앱.',
      's1Title': '1. 소개',
      's1Content':
          '"웨슬리 가족" 앱에 오신 것을 환영합니다. 저희는 귀하의 개인정보를 존중하며 개인 데이터를 보호하기 위해 노력합니다. 이 개인정보 처리방침은 모바일 앱을 사용할 때 저희가 귀하의 데이터를 어떻게 처리하는지 알려 드립니다.',
      's2Title': '2. 데이터 관리 책임자',
      's2Content':
          '"웨슬리 가족" 앱은 웨슬리안 감리교 전통의 전기, 설교, 찬송가를 전파하기 위한 비영리 가족 프로젝트로 운영됩니다.',
      's3Title': '3. 수집하는 데이터',
      's3Content':
          '저희 앱은 개인 데이터를 직접 수집하지 않습니다. 앱은 주로 사이트 heritage-wesley.netlify.app 을 불러오는 내장 웹 브라우저(WebView)로 작동합니다.\n\n생성될 수 있는 기술 데이터는 다음과 같습니다:\n• 네트워크 오류 발생 시 진단 로그(전송되지 않음)\n• 네트워크 연결 상태(기기 내에서만 확인)',
      's4Title': '4. 네트워크 연결',
      's4Content':
          '앱은 오프라인 상태일 때 알려 주고 연결이 복구되면 콘텐츠를 자동으로 다시 불러오기 위해서만 인터넷 연결 상태를 확인합니다. 이러한 확인은 기기 내에서 이루어지며 연결 데이터는 외부 서버로 전송되지 않습니다.',
      's5Title': '5. 웹 콘텐츠 및 쿠키',
      's5Content':
          '앱에 표시되는 콘텐츠는 외부 웹사이트 heritage-wesley.netlify.app 에서 제공됩니다. 이 사이트는 탐색 환경을 개선하기 위해 쿠키 또는 로컬 저장소 기술(LocalStorage)을 사용할 수 있습니다. 데이터 처리 방식에 대한 자세한 내용은 Netlify의 개인정보 처리방침을 참고하시기 바랍니다.',
      's6Title': '6. 데이터 보안',
      's6Content':
          '저희는 귀하의 정보 보안을 중요하게 생각합니다. 앱은 웹 콘텐츠를 불러오기 위해 HTTPS 연결을 사용합니다. 본 앱에는 자체 서버가 없으므로 저희 서버에 개인 데이터가 저장되지 않습니다.',
      's7Title': '7. 미성년자 보호',
      's7Content':
          '저희 앱은 감리교 및 웨슬리 전통에 대해 알고자 하는 일반 대중을 대상으로 합니다. 저희는 13세 미만 아동의 데이터를 고의로 수집하지 않습니다.',
      's8Title': '8. 본 방침의 변경',
      's8Content':
          '저희는 언제든지 이 개인정보 처리방침을 변경할 권리를 보유합니다. 중요한 변경이 있을 경우 이 문서 상단의 "최종 업데이트" 날짜가 갱신됩니다. 이 방침을 정기적으로 확인하시기 바랍니다.',
      's9Title': '9. 문의하기',
      's9Content':
          '이 개인정보 처리방침 또는 귀하의 데이터 처리에 대해 궁금한 점이 있으면 웹사이트를 통해 문의하실 수 있습니다: heritage-wesley.netlify.app',
    },
    'tr': <String, String>{
      'appTitle': 'Wesley Ailesi',
      'librarySubtitle': 'Metodist kütüphanesi',
      'menuTooltip': 'Menü',
      'menuPrivacy': 'Gizlilik kuralları',
      'menuLogout': 'Çıkış yap',
      'logoutTitle': 'Çıkış yap',
      'logoutMessage': 'Uygulamadan çıkış yapmak istediğinizden emin misiniz?',
      'cancel': 'İptal',
      'logoutConfirm': 'Çıkış yap',
      'logoutSuccess': 'Başarıyla çıkış yapıldı',
      'logoutError': 'Çıkış yapılırken hata oluştu',
      'offlineTitle': 'Bağlantı kesildi',
      'offlineMessage':
          'En yeni biyografileri, vaazları ve ilahileri görüntülemek için lütfen internet bağlantınızı kontrol edin.',
      'retry': 'Tekrar dene',
      'privacyTitle': 'Gizlilik politikası',
      'backTooltip': 'Geri',
      'lastUpdated': 'Son güncelleme: Temmuz 2025',
      'footer':
          '© 2025 Wesley Ailesi — Wesleyci Metodist geleneğine adanmış uygulama.',
      's1Title': '1. Giriş',
      's1Content':
          '"Wesley Ailesi" uygulamasına hoş geldiniz. Gizliliğinize saygı duyuyor ve kişisel verilerinizi korumayı taahhüt ediyoruz. Bu gizlilik politikası, mobil uygulamamızı kullandığınızda verilerinizi nasıl işlediğimiz hakkında sizi bilgilendirir.',
      's2Title': '2. Veri sorumlusu',
      's2Content':
          '"Wesley Ailesi" uygulaması, Wesleyci Metodist geleneğine ait biyografileri, vaazları ve ilahileri yaymaya adanmış, ticari olmayan bir aile projesi kapsamında yönetilmektedir.',
      's3Title': '3. Toplanan veriler',
      's3Content':
          'Uygulamamız doğrudan hiçbir kişisel veri toplamaz. Uygulama esas olarak heritage-wesley.netlify.app sitesini yükleyen yerleşik bir web tarayıcısı (WebView) olarak çalışır.\n\nOluşturulabilecek tek teknik veriler şunlardır:\n• Ağ hatası durumunda tanılama kayıtları (iletilmez)\n• Ağ bağlantısının durumu (yalnızca yerel olarak kontrol edilir)',
      's4Title': '4. Ağ bağlantısı',
      's4Content':
          'Uygulama, internet bağlantınızın durumunu yalnızca çevrimdışı olduğunuzda sizi bilgilendirmek ve bağlantı yeniden kurulduğunda içeriği otomatik olarak yeniden yüklemek için kontrol eder. Bu kontroller cihazınızda yerel olarak yapılır ve hiçbir bağlantı verisi harici sunuculara iletilmez.',
      's5Title': '5. Web içeriği ve çerezler',
      's5Content':
          'Uygulamada gösterilen içerik, harici web sitesi heritage-wesley.netlify.app adresinden gelir. Bu site, gezinme deneyimini iyileştirmek için çerezler veya yerel depolama teknolojileri (LocalStorage) kullanabilir. Verileri nasıl işledikleri hakkında daha fazla bilgi için Netlify\'ın gizlilik politikasını incelemenizi öneririz.',
      's6Title': '6. Veri güvenliği',
      's6Content':
          'Bilgilerinizin güvenliğini ciddiye alıyoruz. Uygulama, web içeriğini yüklemek için HTTPS bağlantıları kullanır. Bu uygulama kapsamında sunucularımız olmadığından, sunucularımızda hiçbir kişisel veri saklanmaz.',
      's7Title': '7. Reşit olmayanların korunması',
      's7Content':
          'Uygulamamız, Metodist ve Wesleyci gelenek hakkında bilgi edinmek isteyen genel bir kitleye yöneliktir. 13 yaşından küçük çocuklardan bilerek hiçbir veri toplamıyoruz.',
      's8Title': '8. Bu politikadaki değişiklikler',
      's8Content':
          'Bu gizlilik politikasını istediğimiz zaman değiştirme hakkını saklı tutarız. Önemli bir değişiklik durumunda, bu belgenin üst kısmındaki "son güncelleme" tarihi güncellenir. Bu politikayı düzenli olarak incelemenizi öneririz.',
      's9Title': '9. Bize ulaşın',
      's9Content':
          'Bu gizlilik politikası veya verilerinizin işlenmesi hakkında sorularınız varsa, bizimle web sitesi üzerinden iletişime geçebilirsiniz: heritage-wesley.netlify.app',
    },
    'pl': <String, String>{
      'appTitle': 'Rodzina Wesleyów',
      'librarySubtitle': 'Biblioteka metodystyczna',
      'menuTooltip': 'Menu',
      'menuPrivacy': 'Zasady prywatności',
      'menuLogout': 'Wyloguj się',
      'logoutTitle': 'Wylogowanie',
      'logoutMessage': 'Czy na pewno chcesz się wylogować z aplikacji?',
      'cancel': 'Anuluj',
      'logoutConfirm': 'Wyloguj się',
      'logoutSuccess': 'Wylogowano pomyślnie',
      'logoutError': 'Błąd podczas wylogowywania',
      'offlineTitle': 'Utracono połączenie',
      'offlineMessage':
          'Sprawdź połączenie z Internetem, aby zapoznać się z najnowszymi biografiami, kazaniami i pieśniami.',
      'retry': 'Spróbuj ponownie',
      'privacyTitle': 'Polityka prywatności',
      'backTooltip': 'Wstecz',
      'lastUpdated': 'Ostatnia aktualizacja: lipiec 2025',
      'footer':
          '© 2025 Rodzina Wesleyów — Aplikacja poświęcona tradycji metodystyczno-wesleyańskiej.',
      's1Title': '1. Wprowadzenie',
      's1Content':
          'Witamy w aplikacji "Rodzina Wesleyów". Szanujemy Twoją prywatność i zobowiązujemy się chronić Twoje dane osobowe. Niniejsza polityka prywatności informuje o tym, jak przetwarzamy Twoje dane podczas korzystania z naszej aplikacji mobilnej.',
      's2Title': '2. Administrator danych',
      's2Content':
          'Aplikacja "Rodzina Wesleyów" jest prowadzona w ramach niekomercyjnego projektu rodzinnego poświęconego upowszechnianiu biografii, kazań i pieśni z tradycji metodystyczno-wesleyańskiej.',
      's3Title': '3. Gromadzone dane',
      's3Content':
          'Nasza aplikacja nie gromadzi bezpośrednio żadnych danych osobowych. Aplikacja działa głównie jako wbudowana przeglądarka internetowa (WebView), która ładuje witrynę heritage-wesley.netlify.app.\n\nJedyne dane techniczne, które mogą być generowane, to:\n• Dzienniki diagnostyczne w przypadku błędu sieci (nieprzesyłane)\n• Stan połączenia sieciowego (sprawdzany wyłącznie lokalnie)',
      's4Title': '4. Połączenie sieciowe',
      's4Content':
          'Aplikacja sprawdza stan połączenia z Internetem wyłącznie po to, aby poinformować Cię, gdy jesteś offline, oraz automatycznie ponownie załadować treści po przywróceniu połączenia. Te sprawdzenia odbywają się lokalnie na Twoim urządzeniu i żadne dane o połączeniu nie są przesyłane na zewnętrzne serwery.',
      's5Title': '5. Treści internetowe i pliki cookie',
      's5Content':
          'Treści wyświetlane w aplikacji pochodzą z zewnętrznej witryny heritage-wesley.netlify.app. Witryna ta może używać plików cookie lub technologii lokalnego przechowywania (LocalStorage) w celu poprawy komfortu przeglądania. Zachęcamy do zapoznania się z polityką prywatności Netlify, aby uzyskać więcej informacji o tym, jak przetwarzają dane.',
      's6Title': '6. Bezpieczeństwo danych',
      's6Content':
          'Poważnie traktujemy bezpieczeństwo Twoich informacji. Aplikacja używa połączeń HTTPS do ładowania treści internetowych. Żadne dane osobowe nie są przechowywane na naszych serwerach, ponieważ w ramach tej aplikacji ich nie posiadamy.',
      's7Title': '7. Ochrona nieletnich',
      's7Content':
          'Nasza aplikacja jest przeznaczona dla szerokiego grona odbiorców, którzy chcą poznać tradycję metodystyczną i wesleyańską. Świadomie nie gromadzimy żadnych danych dzieci poniżej 13 roku życia.',
      's8Title': '8. Zmiany w niniejszej polityce',
      's8Content':
          'Zastrzegamy sobie prawo do zmiany niniejszej polityki prywatności w dowolnym momencie. W przypadku istotnej zmiany data "ostatniej aktualizacji" na górze tego dokumentu zostanie zaktualizowana. Zachęcamy do regularnego zapoznawania się z tą polityką.',
      's9Title': '9. Kontakt',
      's9Content':
          'Jeśli masz pytania dotyczące niniejszej polityki prywatności lub przetwarzania Twoich danych, możesz skontaktować się z nami za pośrednictwem witryny: heritage-wesley.netlify.app',
    },
    'hi': <String, String>{
      'appTitle': 'वेस्ली परिवार',
      'librarySubtitle': 'मेथोडिस्ट पुस्तकालय',
      'menuTooltip': 'मेनू',
      'menuPrivacy': 'गोपनीयता नियम',
      'menuLogout': 'लॉग आउट',
      'logoutTitle': 'लॉग आउट',
      'logoutMessage': 'क्या आप वाकई ऐप से लॉग आउट करना चाहते हैं?',
      'cancel': 'रद्द करें',
      'logoutConfirm': 'लॉग आउट करें',
      'logoutSuccess': 'सफलतापूर्वक लॉग आउट किया गया',
      'logoutError': 'लॉग आउट करते समय त्रुटि हुई',
      'offlineTitle': 'कनेक्शन टूट गया',
      'offlineMessage':
          'नवीनतम जीवनियाँ, उपदेश और भजन देखने के लिए कृपया अपना इंटरनेट कनेक्शन जाँचें।',
      'retry': 'पुनः प्रयास करें',
      'privacyTitle': 'गोपनीयता नीति',
      'backTooltip': 'वापस',
      'lastUpdated': 'अंतिम अपडेट: जुलाई 2025',
      'footer':
          '© 2025 वेस्ली परिवार — वेस्लीयन मेथोडिस्ट परंपरा को समर्पित ऐप।',
      's1Title': '1. परिचय',
      's1Content':
          '"वेस्ली परिवार" ऐप में आपका स्वागत है। हम आपकी निजता का सम्मान करते हैं और आपके व्यक्तिगत डेटा की सुरक्षा के लिए प्रतिबद्ध हैं। यह गोपनीयता नीति आपको बताती है कि जब आप हमारे मोबाइल ऐप का उपयोग करते हैं तो हम आपके डेटा को कैसे संसाधित करते हैं।',
      's2Title': '2. डेटा नियंत्रक',
      's2Content':
          '"वेस्ली परिवार" ऐप एक गैर-व्यावसायिक पारिवारिक परियोजना के रूप में संचालित है, जो वेस्लीयन मेथोडिस्ट परंपरा की जीवनियों, उपदेशों और भजनों के प्रसार के लिए समर्पित है।',
      's3Title': '3. एकत्र किया गया डेटा',
      's3Content':
          'हमारा ऐप सीधे कोई व्यक्तिगत डेटा एकत्र नहीं करता। ऐप मुख्य रूप से एक अंतर्निहित वेब ब्राउज़र (WebView) के रूप में काम करता है जो heritage-wesley.netlify.app साइट को लोड करता है।\n\nकेवल निम्नलिखित तकनीकी डेटा उत्पन्न हो सकता है:\n• नेटवर्क त्रुटि की स्थिति में निदान लॉग (प्रेषित नहीं किए जाते)\n• नेटवर्क कनेक्टिविटी की स्थिति (केवल स्थानीय रूप से जाँची जाती है)',
      's4Title': '4. नेटवर्क कनेक्टिविटी',
      's4Content':
          'ऐप आपके इंटरनेट कनेक्शन की स्थिति केवल इसलिए जाँचता है ताकि आपको सूचित किया जा सके जब आप ऑफ़लाइन हों और कनेक्शन बहाल होने पर सामग्री को स्वतः पुनः लोड किया जा सके। ये जाँच आपके डिवाइस पर स्थानीय रूप से की जाती हैं और कोई भी कनेक्शन डेटा बाहरी सर्वरों को नहीं भेजा जाता।',
      's5Title': '5. वेब सामग्री और कुकीज़',
      's5Content':
          'ऐप में दिखाई जाने वाली सामग्री बाहरी वेबसाइट heritage-wesley.netlify.app से आती है। यह साइट ब्राउज़िंग अनुभव को बेहतर बनाने के लिए कुकीज़ या स्थानीय संग्रहण तकनीकों (LocalStorage) का उपयोग कर सकती है। उनके डेटा प्रबंधन के बारे में अधिक जानकारी के लिए हम आपको Netlify की गोपनीयता नीति देखने के लिए आमंत्रित करते हैं।',
      's6Title': '6. डेटा सुरक्षा',
      's6Content':
          'हम आपकी जानकारी की सुरक्षा को गंभीरता से लेते हैं। ऐप वेब सामग्री लोड करने के लिए HTTPS कनेक्शन का उपयोग करता है। हमारे सर्वरों पर कोई व्यक्तिगत डेटा संग्रहीत नहीं किया जाता, क्योंकि इस ऐप के लिए हमारे पास कोई सर्वर नहीं है।',
      's7Title': '7. नाबालिगों की सुरक्षा',
      's7Content':
          'हमारा ऐप उन सामान्य उपयोगकर्ताओं के लिए है जो मेथोडिस्ट और वेस्लीयन परंपरा के बारे में जानना चाहते हैं। हम जानबूझकर 13 वर्ष से कम आयु के बच्चों से कोई डेटा एकत्र नहीं करते।',
      's8Title': '8. इस नीति में बदलाव',
      's8Content':
          'हम किसी भी समय इस गोपनीयता नीति को बदलने का अधिकार सुरक्षित रखते हैं। किसी महत्वपूर्ण बदलाव की स्थिति में, इस दस्तावेज़ के शीर्ष पर "अंतिम अपडेट" की तिथि अपडेट की जाएगी। हम आपको इस नीति को नियमित रूप से देखने के लिए प्रोत्साहित करते हैं।',
      's9Title': '9. हमसे संपर्क करें',
      's9Content':
          'यदि इस गोपनीयता नीति या आपके डेटा के प्रसंस्करण के बारे में आपके कोई प्रश्न हैं, तो आप वेबसाइट के माध्यम से हमसे संपर्क कर सकते हैं: heritage-wesley.netlify.app',
    },
    'vi': <String, String>{
      'appTitle': 'Gia đình Wesley',
      'librarySubtitle': 'Thư viện Giám Lý',
      'menuTooltip': 'Trình đơn',
      'menuPrivacy': 'Quy định về quyền riêng tư',
      'menuLogout': 'Đăng xuất',
      'logoutTitle': 'Đăng xuất',
      'logoutMessage': 'Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng không?',
      'cancel': 'Hủy',
      'logoutConfirm': 'Đăng xuất',
      'logoutSuccess': 'Đăng xuất thành công',
      'logoutError': 'Lỗi khi đăng xuất',
      'offlineTitle': 'Mất kết nối',
      'offlineMessage':
          'Vui lòng kiểm tra kết nối Internet của bạn để xem các tiểu sử, bài giảng và thánh ca mới nhất.',
      'retry': 'Thử lại',
      'privacyTitle': 'Chính sách quyền riêng tư',
      'backTooltip': 'Quay lại',
      'lastUpdated': 'Cập nhật lần cuối: Tháng 7 năm 2025',
      'footer':
          '© 2025 Gia đình Wesley — Ứng dụng dành cho truyền thống Giám Lý Wesley.',
      's1Title': '1. Giới thiệu',
      's1Content':
          'Chào mừng bạn đến với ứng dụng "Gia đình Wesley". Chúng tôi tôn trọng quyền riêng tư của bạn và cam kết bảo vệ dữ liệu cá nhân của bạn. Chính sách quyền riêng tư này thông báo cho bạn về cách chúng tôi xử lý dữ liệu của bạn khi bạn sử dụng ứng dụng di động của chúng tôi.',
      's2Title': '2. Bên kiểm soát dữ liệu',
      's2Content':
          'Ứng dụng "Gia đình Wesley" được vận hành trong khuôn khổ một dự án gia đình phi thương mại, nhằm phổ biến các tiểu sử, bài giảng và thánh ca thuộc truyền thống Giám Lý Wesley.',
      's3Title': '3. Dữ liệu được thu thập',
      's3Content':
          'Ứng dụng của chúng tôi không trực tiếp thu thập bất kỳ dữ liệu cá nhân nào. Ứng dụng chủ yếu hoạt động như một trình duyệt web tích hợp (WebView) tải trang heritage-wesley.netlify.app.\n\nDữ liệu kỹ thuật duy nhất có thể được tạo ra là:\n• Nhật ký chẩn đoán khi xảy ra lỗi mạng (không được truyền đi)\n• Trạng thái kết nối mạng (chỉ kiểm tra cục bộ)',
      's4Title': '4. Kết nối mạng',
      's4Content':
          'Ứng dụng kiểm tra trạng thái kết nối Internet của bạn chỉ để thông báo khi bạn ngoại tuyến và tự động tải lại nội dung khi kết nối được khôi phục. Các lần kiểm tra này được thực hiện cục bộ trên thiết bị của bạn và không có dữ liệu kết nối nào được gửi đến máy chủ bên ngoài.',
      's5Title': '5. Nội dung web và cookie',
      's5Content':
          'Nội dung hiển thị trong ứng dụng đến từ trang web bên ngoài heritage-wesley.netlify.app. Trang này có thể sử dụng cookie hoặc công nghệ lưu trữ cục bộ (LocalStorage) để cải thiện trải nghiệm duyệt web. Chúng tôi mời bạn xem chính sách quyền riêng tư của Netlify để biết thêm thông tin về cách họ quản lý dữ liệu.',
      's6Title': '6. Bảo mật dữ liệu',
      's6Content':
          'Chúng tôi rất coi trọng việc bảo mật thông tin của bạn. Ứng dụng sử dụng kết nối HTTPS để tải nội dung web. Không có dữ liệu cá nhân nào được lưu trữ trên máy chủ của chúng tôi, vì chúng tôi không có máy chủ trong khuôn khổ ứng dụng này.',
      's7Title': '7. Bảo vệ trẻ vị thành niên',
      's7Content':
          'Ứng dụng của chúng tôi dành cho công chúng nói chung muốn tìm hiểu về truyền thống Giám Lý và Wesley. Chúng tôi không cố ý thu thập bất kỳ dữ liệu nào từ trẻ em dưới 13 tuổi.',
      's8Title': '8. Thay đổi chính sách này',
      's8Content':
          'Chúng tôi bảo lưu quyền sửa đổi chính sách quyền riêng tư này bất kỳ lúc nào. Trong trường hợp có thay đổi quan trọng, ngày "cập nhật lần cuối" ở đầu tài liệu này sẽ được cập nhật. Chúng tôi khuyến khích bạn thường xuyên xem lại chính sách này.',
      's9Title': '9. Liên hệ với chúng tôi',
      's9Content':
          'Nếu bạn có câu hỏi về chính sách quyền riêng tư này hoặc việc xử lý dữ liệu của bạn, bạn có thể liên hệ với chúng tôi qua trang web: heritage-wesley.netlify.app',
    },
    'id': <String, String>{
      'appTitle': 'Keluarga Wesley',
      'librarySubtitle': 'Perpustakaan Metodis',
      'menuTooltip': 'Menu',
      'menuPrivacy': 'Aturan privasi',
      'menuLogout': 'Keluar',
      'logoutTitle': 'Keluar',
      'logoutMessage': 'Apakah Anda yakin ingin keluar dari aplikasi?',
      'cancel': 'Batal',
      'logoutConfirm': 'Keluar',
      'logoutSuccess': 'Berhasil keluar',
      'logoutError': 'Terjadi kesalahan saat keluar',
      'offlineTitle': 'Koneksi terputus',
      'offlineMessage':
          'Silakan periksa koneksi Internet Anda untuk melihat biografi, khotbah, dan kidung terbaru.',
      'retry': 'Coba lagi',
      'privacyTitle': 'Kebijakan privasi',
      'backTooltip': 'Kembali',
      'lastUpdated': 'Terakhir diperbarui: Juli 2025',
      'footer':
          '© 2025 Keluarga Wesley — Aplikasi yang didedikasikan untuk tradisi Metodis Wesleyan.',
      's1Title': '1. Pendahuluan',
      's1Content':
          'Selamat datang di aplikasi "Keluarga Wesley". Kami menghormati privasi Anda dan berkomitmen melindungi data pribadi Anda. Kebijakan privasi ini memberi tahu Anda tentang cara kami memproses data Anda saat Anda menggunakan aplikasi seluler kami.',
      's2Title': '2. Pengendali data',
      's2Content':
          'Aplikasi "Keluarga Wesley" dikelola dalam kerangka proyek keluarga nonkomersial yang didedikasikan untuk menyebarkan biografi, khotbah, dan kidung dari tradisi Metodis Wesleyan.',
      's3Title': '3. Data yang dikumpulkan',
      's3Content':
          'Aplikasi kami tidak mengumpulkan data pribadi apa pun secara langsung. Aplikasi ini terutama berfungsi sebagai peramban web bawaan (WebView) yang memuat situs heritage-wesley.netlify.app.\n\nSatu-satunya data teknis yang mungkin dihasilkan adalah:\n• Log diagnostik jika terjadi kesalahan jaringan (tidak dikirim)\n• Status konektivitas jaringan (hanya diperiksa secara lokal)',
      's4Title': '4. Konektivitas jaringan',
      's4Content':
          'Aplikasi memeriksa status koneksi Internet Anda hanya untuk memberi tahu Anda saat Anda offline dan untuk memuat ulang konten secara otomatis saat koneksi pulih. Pemeriksaan ini dilakukan secara lokal di perangkat Anda dan tidak ada data koneksi yang dikirim ke server eksternal.',
      's5Title': '5. Konten web dan cookie',
      's5Content':
          'Konten yang ditampilkan di aplikasi berasal dari situs web eksternal heritage-wesley.netlify.app. Situs ini mungkin menggunakan cookie atau teknologi penyimpanan lokal (LocalStorage) untuk meningkatkan pengalaman menjelajah. Kami mengundang Anda untuk membaca kebijakan privasi Netlify untuk informasi lebih lanjut tentang cara mereka mengelola data.',
      's6Title': '6. Keamanan data',
      's6Content':
          'Kami menanggapi keamanan informasi Anda dengan serius. Aplikasi menggunakan koneksi HTTPS untuk memuat konten web. Tidak ada data pribadi yang disimpan di server kami, karena kami tidak memiliki server dalam kerangka aplikasi ini.',
      's7Title': '7. Perlindungan anak di bawah umur',
      's7Content':
          'Aplikasi kami ditujukan bagi khalayak umum yang ingin mengetahui tradisi Metodis dan Wesleyan. Kami tidak dengan sengaja mengumpulkan data apa pun dari anak-anak di bawah usia 13 tahun.',
      's8Title': '8. Perubahan kebijakan ini',
      's8Content':
          'Kami berhak mengubah kebijakan privasi ini kapan saja. Jika terjadi perubahan yang substansial, tanggal "terakhir diperbarui" di bagian atas dokumen ini akan diperbarui. Kami mendorong Anda untuk meninjau kebijakan ini secara berkala.',
      's9Title': '9. Hubungi kami',
      's9Content':
          'Jika Anda memiliki pertanyaan tentang kebijakan privasi ini atau pemrosesan data Anda, Anda dapat menghubungi kami melalui situs web: heritage-wesley.netlify.app',
    },
    'sv': <String, String>{
      'appTitle': 'Familjen Wesley',
      'librarySubtitle': 'Metodistiskt bibliotek',
      'menuTooltip': 'Meny',
      'menuPrivacy': 'Integritetsregler',
      'menuLogout': 'Logga ut',
      'logoutTitle': 'Logga ut',
      'logoutMessage': 'Är du säker på att du vill logga ut från appen?',
      'cancel': 'Avbryt',
      'logoutConfirm': 'Logga ut',
      'logoutSuccess': 'Du har loggats ut',
      'logoutError': 'Fel vid utloggning',
      'offlineTitle': 'Anslutningen bröts',
      'offlineMessage':
          'Kontrollera din internetanslutning för att se de senaste biografierna, predikningarna och psalmerna.',
      'retry': 'Försök igen',
      'privacyTitle': 'Integritetspolicy',
      'backTooltip': 'Tillbaka',
      'lastUpdated': 'Senast uppdaterad: juli 2025',
      'footer':
          '© 2025 Familjen Wesley — En app tillägnad den wesleyanska metodisttraditionen.',
      's1Title': '1. Inledning',
      's1Content':
          'Välkommen till appen "Familjen Wesley". Vi respekterar din integritet och åtar oss att skydda dina personuppgifter. Denna integritetspolicy informerar dig om hur vi behandlar dina uppgifter när du använder vår mobilapp.',
      's2Title': '2. Personuppgiftsansvarig',
      's2Content':
          'Appen "Familjen Wesley" drivs inom ramen för ett icke-kommersiellt familjeprojekt som ägnas åt att sprida biografier, predikningar och psalmer från den wesleyanska metodisttraditionen.',
      's3Title': '3. Insamlade uppgifter',
      's3Content':
          'Vår app samlar inte in några personuppgifter direkt. Appen fungerar främst som en inbyggd webbläsare (WebView) som läser in webbplatsen heritage-wesley.netlify.app.\n\nDe enda tekniska uppgifter som kan genereras är:\n• Diagnostikloggar vid nätverksfel (skickas inte)\n• Status för nätverksanslutningen (kontrolleras endast lokalt)',
      's4Title': '4. Nätverksanslutning',
      's4Content':
          'Appen kontrollerar statusen för din internetanslutning endast för att informera dig när du är offline och för att automatiskt läsa in innehållet igen när anslutningen återställs. Dessa kontroller görs lokalt på din enhet och inga anslutningsuppgifter skickas till externa servrar.',
      's5Title': '5. Webbinnehåll och cookies',
      's5Content':
          'Innehållet som visas i appen kommer från den externa webbplatsen heritage-wesley.netlify.app. Denna webbplats kan använda cookies eller lokal lagringsteknik (LocalStorage) för att förbättra surfupplevelsen. Vi uppmanar dig att läsa Netlifys integritetspolicy för mer information om hur de hanterar uppgifter.',
      's6Title': '6. Datasäkerhet',
      's6Content':
          'Vi tar säkerheten för dina uppgifter på allvar. Appen använder HTTPS-anslutningar för att läsa in webbinnehåll. Inga personuppgifter lagras på våra servrar, eftersom vi inte har några inom ramen för denna app.',
      's7Title': '7. Skydd av minderåriga',
      's7Content':
          'Vår app riktar sig till en allmän publik som vill lära sig om den metodistiska och wesleyanska traditionen. Vi samlar inte medvetet in några uppgifter från barn under 13 år.',
      's8Title': '8. Ändringar av denna policy',
      's8Content':
          'Vi förbehåller oss rätten att när som helst ändra denna integritetspolicy. Vid väsentliga ändringar uppdateras datumet för "senast uppdaterad" högst upp i detta dokument. Vi uppmuntrar dig att regelbundet läsa denna policy.',
      's9Title': '9. Kontakta oss',
      's9Content':
          'Om du har frågor om denna integritetspolicy eller behandlingen av dina uppgifter kan du kontakta oss via webbplatsen: heritage-wesley.netlify.app',
    },
    'ro': <String, String>{
      'appTitle': 'Familia Wesley',
      'librarySubtitle': 'Bibliotecă metodistă',
      'menuTooltip': 'Meniu',
      'menuPrivacy': 'Reguli de confidențialitate',
      'menuLogout': 'Deconectare',
      'logoutTitle': 'Deconectare',
      'logoutMessage': 'Sigur doriți să vă deconectați din aplicație?',
      'cancel': 'Anulează',
      'logoutConfirm': 'Deconectează-te',
      'logoutSuccess': 'Deconectare reușită',
      'logoutError': 'Eroare la deconectare',
      'offlineTitle': 'Conexiune pierdută',
      'offlineMessage':
          'Verificați conexiunea la internet pentru a consulta cele mai recente biografii, predici și cântări.',
      'retry': 'Reîncearcă',
      'privacyTitle': 'Politica de confidențialitate',
      'backTooltip': 'Înapoi',
      'lastUpdated': 'Ultima actualizare: iulie 2025',
      'footer':
          '© 2025 Familia Wesley — Aplicație dedicată tradiției metodiste wesleyene.',
      's1Title': '1. Introducere',
      's1Content':
          'Bine ați venit în aplicația "Familia Wesley". Vă respectăm confidențialitatea și ne angajăm să vă protejăm datele personale. Această politică de confidențialitate vă informează despre modul în care vă prelucrăm datele atunci când utilizați aplicația noastră mobilă.',
      's2Title': '2. Operatorul de date',
      's2Content':
          'Aplicația "Familia Wesley" este gestionată în cadrul unui proiect familial necomercial, dedicat răspândirii biografiilor, predicilor și cântărilor din tradiția metodistă wesleyană.',
      's3Title': '3. Date colectate',
      's3Content':
          'Aplicația noastră nu colectează direct niciun fel de date personale. Aplicația funcționează în principal ca un browser web integrat (WebView) care încarcă site-ul heritage-wesley.netlify.app.\n\nSingurele date tehnice care pot fi generate sunt:\n• Jurnalele de diagnosticare în caz de eroare de rețea (netransmise)\n• Starea conectivității la rețea (verificată doar local)',
      's4Title': '4. Conectivitatea la rețea',
      's4Content':
          'Aplicația verifică starea conexiunii dvs. la internet doar pentru a vă informa când sunteți offline și pentru a reîncărca automat conținutul atunci când conexiunea este restabilită. Aceste verificări sunt efectuate local pe dispozitivul dvs. și niciun fel de date despre conexiune nu sunt transmise către servere externe.',
      's5Title': '5. Conținut web și cookie-uri',
      's5Content':
          'Conținutul afișat în aplicație provine de pe site-ul extern heritage-wesley.netlify.app. Acest site poate utiliza cookie-uri sau tehnologii de stocare locală (LocalStorage) pentru a îmbunătăți experiența de navigare. Vă invităm să consultați politica de confidențialitate a Netlify pentru mai multe informații despre modul în care gestionează datele.',
      's6Title': '6. Securitatea datelor',
      's6Content':
          'Luăm în serios securitatea informațiilor dvs. Aplicația utilizează conexiuni HTTPS pentru a încărca conținutul web. Nicio dată personală nu este stocată pe serverele noastre, deoarece nu deținem servere în cadrul acestei aplicații.',
      's7Title': '7. Protecția minorilor',
      's7Content':
          'Aplicația noastră se adresează publicului larg care dorește să se informeze despre tradiția metodistă și wesleyană. Nu colectăm cu bună știință niciun fel de date de la copii sub 13 ani.',
      's8Title': '8. Modificări ale acestei politici',
      's8Content':
          'Ne rezervăm dreptul de a modifica această politică de confidențialitate în orice moment. În cazul unei modificări substanțiale, data "ultimei actualizări" din partea de sus a acestui document va fi actualizată. Vă încurajăm să consultați periodic această politică.',
      's9Title': '9. Contactați-ne',
      's9Content':
          'Dacă aveți întrebări privind această politică de confidențialitate sau prelucrarea datelor dvs., ne puteți contacta prin intermediul site-ului: heritage-wesley.netlify.app',
    },
    'el': <String, String>{
      'appTitle': 'Οικογένεια Γουέσλεϊ',
      'librarySubtitle': 'Μεθοδιστική βιβλιοθήκη',
      'menuTooltip': 'Μενού',
      'menuPrivacy': 'Κανόνες απορρήτου',
      'menuLogout': 'Αποσύνδεση',
      'logoutTitle': 'Αποσύνδεση',
      'logoutMessage':
          'Είστε βέβαιοι ότι θέλετε να αποσυνδεθείτε από την εφαρμογή;',
      'cancel': 'Ακύρωση',
      'logoutConfirm': 'Αποσύνδεση',
      'logoutSuccess': 'Η αποσύνδεση ολοκληρώθηκε',
      'logoutError': 'Σφάλμα κατά την αποσύνδεση',
      'offlineTitle': 'Η σύνδεση χάθηκε',
      'offlineMessage':
          'Ελέγξτε τη σύνδεσή σας στο Διαδίκτυο για να δείτε τις πιο πρόσφατες βιογραφίες, κηρύγματα και ύμνους.',
      'retry': 'Δοκιμάστε ξανά',
      'privacyTitle': 'Πολιτική απορρήτου',
      'backTooltip': 'Πίσω',
      'lastUpdated': 'Τελευταία ενημέρωση: Ιούλιος 2025',
      'footer':
          '© 2025 Οικογένεια Γουέσλεϊ — Εφαρμογή αφιερωμένη στην ουεσλιανή μεθοδιστική παράδοση.',
      's1Title': '1. Εισαγωγή',
      's1Content':
          'Καλώς ήρθατε στην εφαρμογή "Οικογένεια Γουέσλεϊ". Σεβόμαστε το απόρρητό σας και δεσμευόμαστε να προστατεύουμε τα προσωπικά σας δεδομένα. Αυτή η πολιτική απορρήτου σάς ενημερώνει για τον τρόπο με τον οποίο επεξεργαζόμαστε τα δεδομένα σας όταν χρησιμοποιείτε την εφαρμογή μας για κινητά.',
      's2Title': '2. Υπεύθυνος επεξεργασίας',
      's2Content':
          'Η εφαρμογή "Οικογένεια Γουέσλεϊ" λειτουργεί στο πλαίσιο ενός μη εμπορικού οικογενειακού έργου, αφιερωμένου στη διάδοση βιογραφιών, κηρυγμάτων και ύμνων της ουεσλιανής μεθοδιστικής παράδοσης.',
      's3Title': '3. Δεδομένα που συλλέγονται',
      's3Content':
          'Η εφαρμογή μας δεν συλλέγει απευθείας κανένα προσωπικό δεδομένο. Η εφαρμογή λειτουργεί κυρίως ως ενσωματωμένο πρόγραμμα περιήγησης ιστού (WebView) που φορτώνει τον ιστότοπο heritage-wesley.netlify.app.\n\nΤα μόνα τεχνικά δεδομένα που ενδέχεται να δημιουργηθούν είναι:\n• Τα αρχεία καταγραφής διαγνωστικών σε περίπτωση σφάλματος δικτύου (δεν μεταδίδονται)\n• Η κατάσταση της σύνδεσης δικτύου (έλεγχος μόνο τοπικά)',
      's4Title': '4. Σύνδεση δικτύου',
      's4Content':
          'Η εφαρμογή ελέγχει την κατάσταση της σύνδεσής σας στο Διαδίκτυο μόνο για να σας ενημερώνει όταν είστε εκτός σύνδεσης και για να φορτώνει αυτόματα ξανά το περιεχόμενο όταν αποκαθίσταται η σύνδεση. Αυτοί οι έλεγχοι πραγματοποιούνται τοπικά στη συσκευή σας και κανένα δεδομένο σύνδεσης δεν μεταδίδεται σε εξωτερικούς διακομιστές.',
      's5Title': '5. Περιεχόμενο ιστού και cookies',
      's5Content':
          'Το περιεχόμενο που εμφανίζεται στην εφαρμογή προέρχεται από τον εξωτερικό ιστότοπο heritage-wesley.netlify.app. Αυτός ο ιστότοπος ενδέχεται να χρησιμοποιεί cookies ή τεχνολογίες τοπικής αποθήκευσης (LocalStorage) για τη βελτίωση της εμπειρίας περιήγησης. Σας προσκαλούμε να διαβάσετε την πολιτική απορρήτου της Netlify για περισσότερες πληροφορίες σχετικά με τον τρόπο διαχείρισης των δεδομένων τους.',
      's6Title': '6. Ασφάλεια δεδομένων',
      's6Content':
          'Λαμβάνουμε σοβαρά υπόψη την ασφάλεια των πληροφοριών σας. Η εφαρμογή χρησιμοποιεί συνδέσεις HTTPS για τη φόρτωση του περιεχομένου ιστού. Κανένα προσωπικό δεδομένο δεν αποθηκεύεται στους διακομιστές μας, καθώς δεν διαθέτουμε διακομιστές στο πλαίσιο αυτής της εφαρμογής.',
      's7Title': '7. Προστασία ανηλίκων',
      's7Content':
          'Η εφαρμογή μας απευθύνεται στο ευρύ κοινό που επιθυμεί να ενημερωθεί για τη μεθοδιστική και ουεσλιανή παράδοση. Δεν συλλέγουμε εν γνώσει μας δεδομένα από παιδιά κάτω των 13 ετών.',
      's8Title': '8. Τροποποιήσεις αυτής της πολιτικής',
      's8Content':
          'Διατηρούμε το δικαίωμα να τροποποιήσουμε αυτή την πολιτική απορρήτου ανά πάσα στιγμή. Σε περίπτωση ουσιαστικής τροποποίησης, η ημερομηνία "τελευταίας ενημέρωσης" στην κορυφή αυτού του εγγράφου θα ενημερωθεί. Σας ενθαρρύνουμε να συμβουλεύεστε τακτικά αυτή την πολιτική.',
      's9Title': '9. Επικοινωνήστε μαζί μας',
      's9Content':
          'Εάν έχετε ερωτήσεις σχετικά με αυτή την πολιτική απορρήτου ή την επεξεργασία των δεδομένων σας, μπορείτε να επικοινωνήσετε μαζί μας μέσω του ιστότοπου: heritage-wesley.netlify.app',
    },
  };
}
