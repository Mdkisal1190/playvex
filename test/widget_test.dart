import 'package:flutter_test/flutter_test.dart';
import 'package:playvex/main.dart';

void main() {
  testWidgets('PLAYVEX home screen renders', (tester) async {
    await tester.pumpWidget(const PlayvexApp());
    expect(find.text('PLAYVEX'), findsOneWidget);
    expect(find.text('YOUR MEDIA,\nYOUR WAY.'), findsOneWidget);
  });
}
