import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/drop_campaign.dart';

import '../fixtures/drops_gql_payloads.dart';

void main() {
  group('DropsInventory.tryParse', () {
    test('reads campaigns in progress and the rewards, newest first', () {
      final inventory = DropsInventory.tryParse(inventoryResponse())!;

      final campaign = inventory.inProgress.single;
      expect(campaign.name, 'Season Rewards');
      expect(campaign.gameName, 'World of Warcraft');
      expect(campaign.startAt, DateTime.utc(2026, 12, 1, 18));
      expect(campaign.boxArtUrl!.path, '/ttv-boxart/18122-285x380.jpg');
      final drop = campaign.drops.single;
      expect(drop.fraction, 0.5);
      expect(drop.state, DropState.inProgress);

      expect(inventory.obtained.map((r) => r.id), ['new', 'old']);
      final pet = inventory.obtained.first;
      expect(pet.isConnected, isFalse);
      expect(pet.gameName, 'World of Warcraft');
      expect(pet.accountLinkUrl, Uri.parse('https://example.com/link'));
      expect(pet.lastAwardedAt, DateTime.utc(2026, 12, 10, 10));
      expect(inventory.obtained.last.accountLinkUrl, isNull);
    });

    test('a complete drop is claimable', () {
      final inventory = DropsInventory.tryParse(
        inventoryResponse(
          campaigns: [inventoryCampaign(watched: 120, instance: 'inst-1')],
        ),
      )!;
      expect(
        inventory.inProgress.single.drops.single.state,
        DropState.claimable,
      );
    });

    test('missing lists are empty, broken entries are skipped', () {
      final inventory = DropsInventory.tryParse({
        'data': {
          'currentUser': {
            'inventory': {
              'gameEventDrops': [
                'junk',
                {'benefit': null},
                {
                  'benefit': {'id': 'x'},
                },
              ],
            },
          },
        },
      })!;
      expect(inventory.inProgress, isEmpty);
      expect(inventory.obtained.single.name, '');
      expect(inventory.obtained.single.isConnected, isTrue);
    });

    test('no inventory or an error is unreadable', () {
      expect(DropsInventory.tryParse(null), isNull);
      expect(
        DropsInventory.tryParse({
          'data': {'currentUser': null},
        }),
        isNull,
      );
      expect(
        DropsInventory.tryParse({
          'errors': [
            {'message': 'failed'},
          ],
        }),
        isNull,
      );
    });
  });

  group('DropCampaign.listFromRewardCampaigns', () {
    test('reads the open reward campaigns', () {
      final [first, sitewide] = DropCampaign.listFromRewardCampaigns(
        rewardCampaignsResponse(),
      )!;
      expect(first.id, 'reward-1');
      expect(first.name, 'Season Rewards');
      expect(first.gameName, 'World of Warcraft');
      expect(first.imageUrl!.path, '/reward-1.png');
      expect(first.detailsUrl.toString(), 'https://example.com/reward-1');
      expect(first.startAt, DateTime.utc(2026, 12));
      expect(first.endAt, DateTime.utc(2026, 12, 31));
      expect(first.offer, const CommunityDropsOffer.watch(120));
      expect(sitewide.gameName, isEmpty);
      expect(sitewide.offer, const CommunityDropsOffer.subs(1));
    });

    test('falls back to the about page', () {
      final campaign = DropCampaign.listFromRewardCampaigns(
        rewardCampaignsResponse([
          {...rewardCampaign(), 'externalURL': null},
        ]),
      )!.single;
      expect(campaign.detailsUrl.toString(), 'https://example.com/about');
    });

    test('an unreadable answer is null', () {
      expect(DropCampaign.listFromRewardCampaigns(null), isNull);
      expect(
        DropCampaign.listFromRewardCampaigns({
          'errors': [
            {'message': 'failed integrity check'},
          ],
          'data': null,
        }),
        isNull,
      );
      expect(
        DropCampaign.listFromRewardCampaigns(rewardCampaignsResponse([])),
        isEmpty,
      );
    });
  });

  group('TimedDrop.countedBy', () {
    final drops = DropCampaign.listFrom(
      signedInDropCampaignsResponse(),
    )!.single.drops;
    final spray = drops.singleWhere((drop) => drop.id == 'drop-b');
    final banner = drops.singleWhere((drop) => drop.id == 'drop-a');
    DropSession session({String dropId = 'drop-b', int minutes = 50}) =>
        DropSession.tryParse(
          dropSessionResponse(dropId: dropId, minutes: minutes),
        ).$2!;

    test('takes the live minutes of the drop Twitch is counting', () {
      final counted = spray.countedBy(session());
      expect(counted.progress!.minutesWatched, 50);
      expect(counted.minutesLeft, 70);
      expect(counted.state, DropState.inProgress);
    });

    test('keeps the rest of the progress as Twitch sent it', () {
      final counted = banner.countedBy(session(dropId: 'drop-a', minutes: 70));
      expect(counted.progress!.dropInstanceId, 'instance-a');
      expect(counted.state, DropState.claimable);
    });

    test('ignores another drop, fewer minutes and no session', () {
      expect(spray.countedBy(session(dropId: 'drop-a')), same(spray));
      expect(spray.countedBy(session(minutes: 10)), same(spray));
      expect(spray.countedBy(null), same(spray));
    });
  });

  group('TimedDrop.progressFrom', () {
    final spray = DropCampaign.listFrom(
      signedInDropCampaignsResponse(),
    )!.single.drops.singleWhere((drop) => drop.id == 'drop-b');
    TimedDrop fresher({String id = 'drop-b', DropProgress? progress}) =>
        TimedDrop(
          id: id,
          rewardName: 'Spray',
          requiredMinutes: 120,
          progress: progress ?? const DropProgress(minutesWatched: 60),
        );

    test('takes the inventory progress of the same drop', () {
      final updated = spray.progressFrom(fresher());
      expect(updated.progress!.minutesWatched, 60);
      expect(updated.minutesLeft, 60);
      expect(updated.rewardName, spray.rewardName);
      expect(updated.requiredMinutes, 120);
    });

    test('ignores another drop, no progress and no inventory', () {
      expect(spray.progressFrom(fresher(id: 'drop-a')), same(spray));
      expect(
        spray.progressFrom(const TimedDrop(id: 'drop-b', rewardName: 'Spray')),
        same(spray),
      );
      expect(spray.progressFrom(null), same(spray));
    });
  });

  group('DropSession.tryParse', () {
    test('reads the channel and minutes counted', () {
      final (known, session) = DropSession.tryParse(dropSessionResponse());
      expect(known, isTrue);
      expect(session!.channelId, '123');
      expect(session.channelLogin, 'shroud');
      expect(session.currentMinutes, 12);
      expect(session.requiredMinutes, 60);
      expect(session.dropId, 'drop-1');
    });

    test('an empty session is known and none', () {
      expect(DropSession.tryParse(dropSessionResponse(active: false)), (
        true,
        null,
      ));
      expect(
        DropSession.tryParse({
          'data': {
            'currentUser': {'dropCurrentSession': null},
          },
        }),
        (true, null),
      );
    });

    test('an unreadable answer is unknown', () {
      expect(DropSession.tryParse(null), (false, null));
      expect(
        DropSession.tryParse({
          'data': {'currentUser': null},
        }),
        (false, null),
      );
      expect(
        DropSession.tryParse({
          'data': {
            'currentUser': {'id': '1'},
          },
        }),
        (false, null),
      );
    });
  });
}
