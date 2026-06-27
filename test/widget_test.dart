import 'package:creatorloop/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows CreatorLoop login screen', (tester) async {
    await tester.pumpWidget(const CreatorLoopApp());

    expect(find.text('CreatorLoop'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create creator profile'), findsOneWidget);
  });

  test('extracts supported YouTube video ids', () {
    expect(
      extractYouTubeVideoId('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
      'dQw4w9WgXcQ',
    );
    expect(
      extractYouTubeVideoId('https://youtube.com/shorts/aqz-KE-bpKQ'),
      'aqz-KE-bpKQ',
    );
    expect(
      extractYouTubeVideoId('https://example.com/watch?v=dQw4w9WgXcQ'),
      isNull,
    );
  });

  test('calculates dynamic in-app watch thresholds', () {
    expect(requiredWatchSeconds(20), 16);
    expect(requiredWatchSeconds(60), 35);
    expect(requiredWatchSeconds(180), 75);
    expect(requiredWatchSeconds(601), 121);
  });
}
