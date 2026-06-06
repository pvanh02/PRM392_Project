import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:project_prm/main.dart';
import 'package:project_prm/features/bookmarks/presentation/providers/bookmark_provider.dart';

void main() {
  testWidgets('Splash page loading test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => BookmarkProvider()),
        ],
        child: const FoldCraftApp(),
      ),
    );

    // Verify that the splash page is displayed with FoldCraft title.
    expect(find.text('FoldCraft'), findsOneWidget);
  });
}
