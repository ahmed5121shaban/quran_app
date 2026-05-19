import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:quran/app.dart';
import 'package:quran/providers/quran_provider.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => QuranProvider(),
        child: const QuranApp(),
      ),
    );

    expect(find.text('القرآن الكريم'), findsWidgets);
  });
}
