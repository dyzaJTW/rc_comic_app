import 'package:flutter_test/flutter_test.dart';
import 'package:rc_comic_app/main.dart';

void main() {
  testWidgets('RC Comic app renders HomeScreen and bottom navigation tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RcComicApp());

    expect(find.text('Continue Reading'), findsOneWidget);
    expect(find.text('Daily Updates'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Fantasy'));
    await tester.pump();
    expect(find.text('Ashes of the Eclipse'), findsWidgets);
  });
}
