import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/drop_campaign.dart';
import 'package:onset/screens/channel/chat/widgets/drops_card.dart';

import '../../../../fixtures/drops_gql_payloads.dart';
import '../../../../helpers/l10n.dart';

void main() {
  final campaigns = DropCampaign.listFrom(signedInDropCampaignsResponse())!;

  final states = <(String, DropSession?, String, String)>[
    (
      'here',
      DropSession.tryParse(
        dropSessionResponse(channelId: '42', dropId: 'drop-a'),
      ).$2,
      'Twitch is counting your Drops here · 12/60 min',
      'Twitch compte vos Drops ici · 12/60\u00a0min',
    ),
    (
      'elsewhere',
      DropSession.tryParse(dropSessionResponse()).$2,
      'Twitch is counting your Drops on shroud',
      'Twitch compte vos Drops sur shroud',
    ),
    (
      'none',
      null,
      'Twitch isn’t counting Drops for you right now',
      'Twitch ne compte vos Drops sur aucune chaîne en ce moment',
    ),
  ];

  for (final (label, session, english, french) in states) {
    for (final locale in [en, fr]) {
      for (final size in [const Size(360, 640), const Size(1280, 800)]) {
        for (final scale in [1.0, 1.3]) {
          testWidgets(
            'session $label in ${locale.languageCode} at $size ×$scale',
            (tester) async {
              await pumpLocalized(
                tester,
                Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: DropsCard(
                      campaigns: campaigns,
                      channelId: '42',
                      sessionKnown: true,
                      session: session,
                    ),
                  ),
                ),
                locale: locale,
                size: size,
                textScale: scale,
              );
              await tester.pump();
              expect(tester.takeException(), isNull);
              expect(
                find.text(locale == fr ? french : english),
                findsOneWidget,
              );
            },
          );
        }
      }
    }
  }

  testWidgets('a session for a drop the card does not show gives no minutes', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DropsCard(
            campaigns: campaigns,
            channelId: '42',
            sessionKnown: true,
            session: DropSession.tryParse(
              dropSessionResponse(
                channelId: '42',
                dropId: 'old-drop',
                minutes: 9088,
              ),
            ).$2,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('9088'), findsNothing);
    expect(find.textContaining('Twitch compte vos Drops'), findsNothing);
  });

  testWidgets('the drop Twitch is counting shows its live minutes', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DropsCard(
            campaigns: campaigns,
            channelId: '42',
            sessionKnown: true,
            session: DropSession.tryParse(
              dropSessionResponse(
                channelId: '42',
                dropId: 'drop-b',
                minutes: 50,
              ),
            ).$2,
          ),
        ),
      ),
      locale: en,
    );
    await tester.pump();
    expect(find.text('70 minutes left'), findsOneWidget);
    expect(find.text('90 minutes left'), findsNothing);
  });

  testWidgets('each drop shows its inventory minutes, the session on top', (
    tester,
  ) async {
    const inventory = DropsInventory(
      inProgress: [
        DropCampaign(
          id: 'campaign-2',
          name: 'Season Rewards',
          drops: [
            TimedDrop(
              id: 'drop-b',
              rewardName: 'Spray',
              requiredMinutes: 120,
              progress: DropProgress(minutesWatched: 60),
            ),
          ],
        ),
      ],
    );
    Future<void> show(DropSession? session) => pumpLocalized(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DropsCard(
            campaigns: campaigns,
            channelId: '42',
            sessionKnown: true,
            session: session,
            inventory: inventory,
          ),
        ),
      ),
      locale: en,
    );

    await show(null);
    await tester.pump();
    expect(find.text('60 minutes left'), findsOneWidget);
    expect(find.text('90 minutes left'), findsNothing);

    await show(
      DropSession.tryParse(
        dropSessionResponse(channelId: '42', dropId: 'drop-b', minutes: 70),
      ).$2,
    );
    await tester.pump();
    expect(find.text('50 minutes left'), findsOneWidget);
  });

  testWidgets('the note no longer says ONSET may not count', (tester) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DropsCard(campaigns: campaigns, channelId: '42'),
        ),
      ),
      locale: en,
    );
    await tester.pump();
    expect(
      find.text('You can only earn Drop progress in one channel at a time.'),
      findsOneWidget,
    );
    expect(find.textContaining('may not add to it'), findsNothing);
  });

  testWidgets('an unknown session shows no line', (tester) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DropsCard(campaigns: campaigns, channelId: '42'),
        ),
      ),
      locale: en,
    );
    await tester.pump();
    expect(find.textContaining('Twitch is counting'), findsNothing);
    expect(find.textContaining('Twitch isn’t counting'), findsNothing);
  });
}
