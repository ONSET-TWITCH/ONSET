import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_community_service.dart';
import 'package:onset/apis/twitch_viewer_actions_service.dart';
import 'package:onset/models/drop_campaign.dart';
import 'package:onset/screens/settings/account/drops_page.dart';
import 'package:onset/screens/settings/stores/auth_store.dart';
import 'package:onset/screens/settings/stores/drops_store.dart';

import '../../../fixtures/drops_gql_payloads.dart';
import '../../../helpers/l10n.dart';

class _Community extends Mock implements TwitchCommunityService {}

class _Actions extends Mock implements TwitchViewerActionsService {}

class _Auth extends Mock implements AuthStore {}

void main() {
  late _Community community;
  late _Actions actions;
  String? token;
  late Map<String, Object?> inventoryBody;
  late Map<String, Object?>? campaignsBody;

  setUp(() {
    community = _Community();
    actions = _Actions();
    token = 'tok';
    inventoryBody = inventoryResponse(
      campaigns: [
        inventoryCampaign(watched: 120, instance: 'inst-1'),
        inventoryCampaign(
          id: 'c2',
          watched: 15,
          required: 90,
          connected: false,
        ),
      ],
    );
    campaignsBody = rewardCampaignsResponse();
    when(
      () => community.getDropsInventory(authToken: any(named: 'authToken')),
    ).thenAnswer((_) async => DropsInventory.tryParse(inventoryBody));
    when(
      () => community.getAvailableDropCampaigns(
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer(
      (_) async => DropCampaign.listFromRewardCampaigns(campaignsBody),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = en,
    Size size = const Size(360, 640),
    double textScale = 1,
  }) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: DropsPage(
          authStore: _Auth(),
          store: DropsStore(
            community: community,
            actions: actions,
            token: () => token,
          ),
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
    await tester.pumpAndSettle();
  }

  Future<void> showCampaigns(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  for (final locale in [en, fr]) {
    for (final size in [const Size(360, 640), const Size(1280, 800)]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets(
          'both tabs fit in ${locale.languageCode} at $size ×$scale',
          (tester) async {
            await pump(tester, locale: locale, size: size, textScale: scale);
            expect(tester.takeException(), isNull);
            expect(
              find.byKey(DropsPage.claimKey('campaign-1-drop')),
              findsOneWidget,
            );
            if (locale == fr) {
              expect(englishLeaks(tester, content: ['Golden Mount']), isEmpty);
            }
            await showCampaigns(
              tester,
              locale == fr ? 'Toutes les campagnes' : 'All campaigns',
            );
            expect(tester.takeException(), isNull);
            expect(find.text('Season Rewards'), findsNWidgets(2));
            expect(
              find.text(
                locale == fr ? 'Regarder 120\u00a0min' : 'Watch 120 min',
              ),
              findsOneWidget,
            );
            expect(
              find.text(locale == fr ? '1\u00a0abonnement' : '1 subscription'),
              findsOneWidget,
            );
            if (locale == fr) expect(englishLeaks(tester), isEmpty);
          },
        );
      }
    }
  }

  testWidgets('inventory shows progress and rewards', (tester) async {
    await pump(tester);
    expect(find.textContaining('Twitch is counting'), findsNothing);
    expect(find.text('16% of 90 minutes'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Old Badge'), 200);
    expect(find.text('Pet'), findsOneWidget);
    expect(find.text('Connection required'), findsOneWidget);
  });

  testWidgets('hours are whole hours', (tester) async {
    inventoryBody = inventoryResponse(campaigns: [inventoryCampaign()]);
    await pump(tester, locale: fr);
    expect(find.text('50\u202f% sur 2\u00a0heures'), findsOneWidget);
  });

  testWidgets('empty and failed states', (tester) async {
    inventoryBody = inventoryResponse(campaigns: [], rewards: []);
    campaignsBody = null;
    await pump(tester);
    expect(find.text('No Drops in progress.'), findsOneWidget);
    expect(find.text('No rewards obtained yet.'), findsOneWidget);
    await showCampaigns(tester, 'All campaigns');
    expect(
      find.text('Couldn’t load your Drops. Pull down to refresh.'),
      findsOneWidget,
    );
  });

  testWidgets('signed out asks to log in and loads nothing', (tester) async {
    token = null;
    await pump(tester);
    expect(find.text('Log in with Twitch'), findsOneWidget);
    verifyZeroInteractions(community);
  });

  testWidgets('claim shows the result and refreshes', (tester) async {
    when(
      () => actions.claimDrop(dropInstanceId: 'inst-1', authToken: 'tok'),
    ).thenAnswer((_) async => DropClaimResult.claimed);
    await pump(tester);
    await tester.tap(find.byKey(DropsPage.claimKey('campaign-1-drop')));
    await tester.pumpAndSettle();
    expect(find.text('Reward claimed.'), findsOneWidget);
    verify(() => community.getDropsInventory(authToken: 'tok')).called(2);
  });

  testWidgets('screen readers name the bars and the claim', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(find.bySemanticsLabel('Claim Golden Mount'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Golden Mount').first),
      matchesSemantics(label: 'Golden Mount', value: '100%'),
    );
    handle.dispose();
  });
}
