import 'package:flutter_test/flutter_test.dart';
import 'package:playvex/main.dart';
import 'package:playvex/shared_link_page.dart';

void main() {
  testWidgets('PLAYVEX discovery home renders for guests', (tester) async {
    await tester.pumpWidget(const PlayvexApp());
    expect(find.text('PLAYVEX'), findsOneWidget);
    expect(find.text('PLAY MORE. DISCOVER MORE.'), findsOneWidget);
  });

  test('shared URL is extracted from text and trailing punctuation is removed', () {
    final page = SharedLinkPage(
      sharedContent: 'Watch this: https://example.com/watch?id=7.',
    );
    expect(page.sharedUrl, 'https://example.com/watch?id=7');
  });

  test('shared content without a web URL is rejected', () {
    final page = SharedLinkPage(sharedContent: 'Just a message with no link');
    expect(page.sharedUrl, isNull);
  });
}
