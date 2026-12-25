import 'package:famille_wesley/youtube_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isYoutubeHost', () {
    test('accepte les hôtes YouTube exacts et leurs sous-domaines', () {
      const hosts = <String>[
        'youtube.com',
        'www.youtube.com',
        'm.youtube.com',
        'music.youtube.com',
        'youtu.be',
        'www.youtu.be',
        'youtube-nocookie.com',
        'www.youtube-nocookie.com',
        'WWW.YOUTUBE.COM',
        'm.youtube.com.',
      ];
      for (final host in hosts) {
        expect(isYoutubeHost(host), isTrue, reason: host);
      }
    });

    test('refuse les hôtes qui ne font que contenir youtube', () {
      const hosts = <String>[
        'notyoutube.com',
        'youtube.com.evil.example',
        'fakeyoutube.com',
        'youtube.com.attacker.net',
        'myyoutube.com',
        'youtube.org',
        'youtu.be.evil.com',
        'notyoutu.be',
        'example.com',
        'heritage-wesley.netlify.app',
        '',
      ];
      for (final host in hosts) {
        expect(isYoutubeHost(host), isFalse, reason: host);
      }
      expect(isYoutubeHost(null), isFalse);
    });
  });

  group('isYoutubeUrl / isYoutubeUri', () {
    test('accepte les liens directs YouTube', () {
      const urls = <String>[
        'https://www.youtube.com/results?search_query=love+divine+hymn',
        'https://youtube.com/watch?v=zGF4A9zxoJM',
        'https://m.youtube.com/watch?v=zGF4A9zxoJM',
        'https://music.youtube.com/watch?v=zGF4A9zxoJM',
        'https://youtu.be/zGF4A9zxoJM',
        'http://www.youtube.com/watch?v=zGF4A9zxoJM',
        'https://www.youtube-nocookie.com/embed/zGF4A9zxoJM',
      ];
      for (final url in urls) {
        expect(isYoutubeUrl(url), isTrue, reason: url);
      }
    });

    test('refuse une query ou un chemin contenant youtube.com', () {
      const urls = <String>[
        'https://example.com/?next=https://youtube.com/watch?v=abc',
        'https://example.com/youtube.com/watch',
        'https://heritage-wesley.netlify.app/?q=youtube.com',
        'https://notyoutube.com/watch?v=abc',
        'https://youtube.com.evil.example/watch?v=abc',
        'ftp://www.youtube.com/watch?v=abc',
        'javascript:alert(1)',
        'not a url',
        '',
      ];
      for (final url in urls) {
        expect(isYoutubeUrl(url), isFalse, reason: url);
      }
      expect(isYoutubeUrl(null), isFalse);
      expect(isYoutubeUri(null), isFalse);
    });
  });

  group('shouldOpenYoutubeExternally', () {
    final youtube = Uri.parse(
      'https://www.youtube.com/results?search_query=hymn',
    );
    final embed = Uri.parse(
      'https://www.youtube.com/embed/zGF4A9zxoJM',
    );
    final other = Uri.parse('https://heritage-wesley.netlify.app/');

    test('ouvre un lien YouTube de la fenêtre principale', () {
      expect(
        shouldOpenYoutubeExternally(uri: youtube, isForMainFrame: true),
        isTrue,
      );
    });

    test('laisse un lecteur YouTube en iframe dans la page', () {
      expect(
        shouldOpenYoutubeExternally(uri: embed, isForMainFrame: false),
        isFalse,
      );
      expect(
        shouldOpenYoutubeExternally(uri: youtube, isForMainFrame: false),
        isFalse,
      );
    });

    test('n\'intercepte pas les autres sites', () {
      expect(
        shouldOpenYoutubeExternally(uri: other, isForMainFrame: true),
        isFalse,
      );
    });
  });
}
