import 'package:flutter_test/flutter_test.dart';

import 'package:artconnect/app/app.dart';

void main() {
  testWidgets('App shell switches between tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const ArtConnectApp());
    await tester.pump();

    expect(
      find.text(
        '\u041a\u0443\u0434\u0430 \u043f\u043e\u0439\u0434\u0435\u043c \u0441\u0435\u0433\u043e\u0434\u043d\u044f\u003f',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('\u041a\u0430\u0442\u0430\u043b\u043e\u0433'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        '\u041d\u0430\u0439\u0442\u0438 \u0441\u043e\u0431\u044b\u0442\u0438\u0435',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('\u041f\u0440\u043e\u0444\u0438\u043b\u044c'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        '\u0410\u043d\u043d\u0430 \u041a\u043e\u0432\u0430\u043b\u0435\u0432\u0430',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Together tab shows candidate feed', (WidgetTester tester) async {
    await tester.pumpWidget(const ArtConnectApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('\u0412\u043c\u0435\u0441\u0442\u0435'));
    await tester.pumpAndSettle();

    expect(find.text('\u041c\u044d\u0442\u0447'), findsOneWidget);
    expect(find.textContaining('%'), findsWidgets);
  });

  testWidgets('Event card opens details page', (WidgetTester tester) async {
    await tester.pumpWidget(const ArtConnectApp());
    await tester.pumpAndSettle();

    await tester.tap(
      find.text(
        '\u0411\u0430\u043b\u0435\u0442 \u00ab\u041b\u0435\u0431\u0435\u0434\u0438\u043d\u043e\u0435 \u043e\u0437\u0435\u0440\u043e\u00bb',
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        '\u041e \u043c\u0435\u0440\u043e\u043f\u0440\u0438\u044f\u0442\u0438\u0438',
      ),
      findsOneWidget,
    );
    expect(find.text('\u043e\u0442 \u0032\u00a0400 \u20bd'), findsOneWidget);
  });
}
