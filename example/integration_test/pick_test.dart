import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:team_review_kit/team_review_kit.dart';
import 'package:team_review_kit_example/bakery_comments.dart';
import 'package:team_review_kit_example/main.dart';
import 'package:team_review_kit_example/order_button.dart';

/// Picks the order button in a real build, which prints its anchor.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('picks the order button', (tester) async {
    debugPrint(
      'BUILD ${kReleaseMode
          ? 'release'
          : kProfileMode
          ? 'profile'
          : 'debug'}',
    );
    await tester.pumpWidget(ExampleApp(store: BakeryComments.sample()));
    await tester.pumpAndSettle();
    // Not by its semantics, which a release build leaves off until asked.
    final label = const CommentsStrings().addComment;
    await tester.tap(
      find.byWidgetPredicate(
        (it) => it is Semantics && it.properties.label == label,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.byType(OrderButton)));
    await tester.pumpAndSettle();

    expect(find.text(const CommentsStrings().area), findsNothing);
  });
}
