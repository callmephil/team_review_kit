import 'package:material_ui/material_ui.dart';
import 'package:team_review_kit/team_review_kit.dart';
import 'package:team_review_kit/testing.dart';

/// Changes who is signed in, and makes the next send fail.
class DemoControls extends StatelessWidget {
  const new({
    required this.store,
    required this.people,
    required this.signedInId,
    required this.onSignedIn,
    super.key,
  });

  final MemoryComments store;
  final List<CommentPerson> people;
  final String signedInId;
  final ValueChanged<String> onSignedIn;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    children: [
      SegmentedButton(
        segments: [
          for (final person in people)
            ButtonSegment(value: person.id, label: Text(person.nickname)),
        ],
        selected: {signedInId},
        onSelectionChanged: (chosen) => chosen.forEach(onSignedIn),
      ),
      ValueListenableBuilder(
        valueListenable: store.nextFailure,
        builder: (context, failure, _) => SwitchListTile.adaptive(
          title: const Text('Make the next send fail'),
          value: failure != null,
          onChanged: (isFailing) =>
              store.nextFailure.value = isFailing ? .refused : null,
        ),
      ),
    ],
  );
}
