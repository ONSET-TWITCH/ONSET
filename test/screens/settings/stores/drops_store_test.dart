import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_community_service.dart';
import 'package:onset/apis/twitch_viewer_actions_service.dart';
import 'package:onset/models/drop_campaign.dart';
import 'package:onset/screens/settings/stores/drops_store.dart';

import '../../../fixtures/drops_gql_payloads.dart';

class _Community extends Mock implements TwitchCommunityService {}

class _Actions extends Mock implements TwitchViewerActionsService {}

void main() {
  late _Community community;
  late _Actions actions;
  String? token;

  DropsStore store() =>
      DropsStore(community: community, actions: actions, token: () => token);

  void answer({DropsInventory? inventory, List<DropCampaign>? campaigns}) {
    when(
      () => community.getDropsInventory(authToken: any(named: 'authToken')),
    ).thenAnswer((_) async => inventory);
    when(
      () => community.getAvailableDropCampaigns(
        authToken: any(named: 'authToken'),
      ),
    ).thenAnswer((_) async => campaigns);
  }

  setUp(() {
    community = _Community();
    actions = _Actions();
    token = 'tok';
  });

  test('signed out asks nothing', () async {
    token = null;
    final drops = store();
    expect(drops.signedOut, isTrue);
    await drops.refresh();
    expect(drops.loaded, isFalse);
    verifyZeroInteractions(community);
  });

  test('loads the inventory and the campaigns', () async {
    answer(
      inventory: DropsInventory.tryParse(inventoryResponse()),
      campaigns: DropCampaign.listFromRewardCampaigns(
        rewardCampaignsResponse(),
      ),
    );
    final drops = store();
    await drops.refresh();
    expect(drops.loaded, isTrue);
    expect(drops.loading, isFalse);
    expect(drops.inventory!.inProgress, hasLength(1));
    expect(drops.campaigns, hasLength(2));
    verifyNever(
      () => community.getCurrentDropSession(
        channelId: any(named: 'channelId'),
        authToken: any(named: 'authToken'),
      ),
    );
  });

  test('empty and failed answers', () async {
    answer(inventory: const DropsInventory());
    final drops = store();
    await drops.refresh();
    expect(drops.inventory!.inProgress, isEmpty);
    expect(drops.campaigns, isNull);
  });

  test('a thrown error leaves both unreadable', () async {
    when(
      () => community.getDropsInventory(authToken: any(named: 'authToken')),
    ).thenThrow(Exception('down'));
    answer();
    when(
      () => community.getDropsInventory(authToken: any(named: 'authToken')),
    ).thenThrow(Exception('down'));
    final drops = store();
    await drops.refresh();
    expect(drops.loaded, isTrue);
    expect(drops.inventory, isNull);
    expect(drops.campaigns, isNull);
  });

  group('claim', () {
    final ready = DropsInventory.tryParse(
      inventoryResponse(
        campaigns: [inventoryCampaign(watched: 120, instance: 'inst-1')],
      ),
    )!.inProgress.single.drops.single;

    test('a claim refreshes the list', () async {
      answer(inventory: const DropsInventory(), campaigns: const []);
      when(
        () => actions.claimDrop(dropInstanceId: 'inst-1', authToken: 'tok'),
      ).thenAnswer((_) async => DropClaimResult.claimed);
      final drops = store();
      final pending = drops.claim(ready);
      expect(drops.claimingDropId, ready.id);
      expect(await pending, DropClaimResult.claimed);
      expect(drops.claimingDropId, isNull);
      verify(() => community.getDropsInventory(authToken: 'tok')).called(1);
    });

    test('a claim during a refresh loads the list again afterwards', () async {
      final firstLoad = Completer<DropsInventory?>();
      var loads = 0;
      when(
        () => community.getDropsInventory(authToken: any(named: 'authToken')),
      ).thenAnswer((_) {
        loads++;
        return loads == 1 ? firstLoad.future : Future.value(const DropsInventory());
      });
      when(
        () => community.getAvailableDropCampaigns(
          authToken: any(named: 'authToken'),
        ),
      ).thenAnswer((_) async => const []);
      when(
        () => actions.claimDrop(dropInstanceId: 'inst-1', authToken: 'tok'),
      ).thenAnswer((_) async => DropClaimResult.claimed);
      final drops = store();
      final loading = drops.refresh();
      expect(await drops.claim(ready), DropClaimResult.claimed);
      firstLoad.complete(const DropsInventory());
      await loading;
      await pumpEventQueue();
      expect(loads, 2);
      expect(drops.loading, isFalse);
    });

    test('a refused claim does not refresh', () async {
      answer();
      when(
        () => actions.claimDrop(dropInstanceId: 'inst-1', authToken: 'tok'),
      ).thenAnswer((_) async => DropClaimResult.integrityRefused);
      final drops = store();
      expect(await drops.claim(ready), DropClaimResult.integrityRefused);
      verifyNever(
        () => community.getDropsInventory(authToken: any(named: 'authToken')),
      );
    });

    test('a drop without an instance is not claimed', () async {
      const drop = TimedDrop(id: 'd', rewardName: 'x');
      expect(await store().claim(drop), isNull);
      verifyZeroInteractions(actions);
    });
  });
}
