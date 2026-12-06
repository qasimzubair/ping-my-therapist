import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_my_therapist/features/music/spotify_service.dart';

/// FR-3.2.3 / UC-05 mood-based music — curated fallback behaviour when no
/// Spotify credentials are present. (Live Spotify search needs credentials and
/// network, so it is verified manually; see the manual guide.)
void main() {
  setUp(() => dotenv.loadFromString(envString: 'SPOTIFY_CLIENT_ID=\nSPOTIFY_CLIENT_SECRET='));
  tearDown(dotenv.clean);

  final service = SpotifyService();

  const moodLabels = [
    'Light & Clear',
    'Chaotic & Scattered',
    'Grounded & Growing',
    'Heavy & Drowning',
    'Cloudy & Low',
    'Wired & On edge',
  ];

  test('every check-in mood label has a curated fallback playlist set', () {
    for (final mood in moodLabels) {
      final playlists = service.getFallbackForMoods([mood]);
      expect(playlists, isNotEmpty, reason: mood);
      for (final p in playlists) {
        expect(p.spotifyUrl, startsWith('https://open.spotify.com/'), reason: mood);
      }
    }
  });

  test('first recognised mood in the list wins', () {
    final matched = service.getFallbackForMoods(['unknown', 'Wired & On edge']);
    expect(matched.first.name, 'Sleep');
  });

  test('unknown-only and empty mood lists return the default fallback', () {
    expect(service.getFallbackForMoods(['nope']), isNotEmpty);
    expect(service.getFallbackForMoods([]), isNotEmpty);
    expect(service.getFallbackForMoods([]).first.spotifyUrl,
        startsWith('https://open.spotify.com/'));
  });

  group('moodSummary', () {
    test('empty -> generic phrase', () => expect(service.moodSummary([]), 'your mood'));
    test('single -> the mood itself',
        () => expect(service.moodSummary(['Cloudy & Low']), 'Cloudy & Low'));
    test('multiple -> first & more',
        () => expect(service.moodSummary(['Cloudy & Low', 'Wired & On edge']), 'Cloudy & Low & more'));
  });

  group('hasCredentials', () {
    test('false when empty', () => expect(service.hasCredentials, isFalse));

    test('false when still the placeholder values', () {
      dotenv.clean();
      dotenv.loadFromString(
          envString:
              'SPOTIFY_CLIENT_ID=your_spotify_client_id_here\nSPOTIFY_CLIENT_SECRET=your_spotify_client_secret_here');
      expect(SpotifyService().hasCredentials, isFalse);
    });

    test('true when both are real non-placeholder values', () {
      dotenv.clean();
      dotenv.loadFromString(envString: 'SPOTIFY_CLIENT_ID=abc123\nSPOTIFY_CLIENT_SECRET=def456');
      expect(SpotifyService().hasCredentials, isTrue);
    });
  });
}
