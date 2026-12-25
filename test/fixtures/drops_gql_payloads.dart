const anonymousDropCampaignsResponse = {
  'data': {
    'user': {
      'id': '1',
      'channel': {
        'viewerDropCampaigns': [
          {
            '__typename': 'DropCampaign',
            'id': 'campaign-1',
            'name': 'Finals Chat Badge',
            'game': {
              'id': '2',
              'name': 'Some Game',
              'boxArtURL':
                  'https://static-cdn.jtvnw.net/ttv-boxart/2-285x380.jpg',
            },
            'owner': {'name': 'Some Publisher'},
            'imageURL': 'https://static-cdn.jtvnw.net/campaign.png',
            'accountLinkURL': 'https://www.twitch.tv/',
            'detailsURL': 'https://help.twitch.tv/details',
            'startAt': '2026-10-14T19:00:00Z',
            'endAt': '2026-11-15T18:59:59.999Z',
            'status': 'ACTIVE',
            'summary': {'isPermanentlyDismissible': false},
            'timeBasedDrops': [
              {
                '__typename': 'TimeBasedDrop',
                'id': 'drop-1',
                'name': 'Finals Supporter',
                'requiredMinutesWatched': 0,
                'requiredSubs': 1,
                'requiredTurboSubs': 0,
                'startAt': '2026-10-14T19:00:00Z',
                'endAt': '2026-11-15T18:59:59.999Z',
                'preconditionDrops': null,
                'benefitEdges': [
                  {
                    '__typename': 'DropBenefitEdge',
                    'benefit': {
                      'id': 'benefit-1',
                      'game': {'name': 'Some Game'},
                      'imageAssetURL':
                          'https://static-cdn.jtvnw.net/reward.png',
                      'name': 'Finals Supporter',
                      'entitlementLimit': 1,
                      'distributionType': 'BADGE',
                    },
                    'entitlementLimit': 1,
                  },
                ],
              },
            ],
          },
        ],
      },
    },
  },
};

const anonymousDropCampaignsSelfError = {
  'errors': [
    {
      'message': 'graphql: got nil for non-null "TimeBasedDropSelfEdge"',
      'path': ['user', 'channel', 'viewerDropCampaigns', 0, 'timeBasedDrops'],
    },
  ],
  'data': {
    'user': {
      'id': '1',
      'channel': {'viewerDropCampaigns': null},
    },
  },
};

const noDropCampaignsResponse = {
  'data': {
    'user': {
      'id': '1',
      'channel': {'viewerDropCampaigns': null},
    },
  },
};

Map<String, Object?> _timedDrop({
  required String id,
  required String name,
  int minutes = 0,
  int subs = 0,
  int turbo = 0,
  Map<String, Object?>? self,
}) => {
  '__typename': 'TimeBasedDrop',
  'id': id,
  'name': name,
  'requiredMinutesWatched': minutes,
  'requiredSubs': subs,
  'requiredTurboSubs': turbo,
  'startAt': '2026-10-14T19:00:00Z',
  'endAt': '2026-11-15T18:59:59.999Z',
  'preconditionDrops': null,
  'benefitEdges': [
    {
      '__typename': 'DropBenefitEdge',
      'benefit': {
        'id': 'benefit-$id',
        'game': {'name': 'Some Game'},
        'imageAssetURL': 'https://static-cdn.jtvnw.net/$id.png',
        'name': '$name reward',
        'entitlementLimit': 1,
        'distributionType': 'DIRECT_ENTITLEMENT',
      },
      'entitlementLimit': 1,
    },
  ],
  'self': self,
};

Map<String, Object?> signedInDropCampaignsResponse({
  bool connected = true,
  List<Map<String, Object?>>? drops,
}) => {
  'data': {
    'user': {
      'id': '1',
      'channel': {
        'viewerDropCampaigns': [
          {
            '__typename': 'DropCampaign',
            'id': 'campaign-2',
            'name': 'Season Rewards',
            'game': {
              'id': '2',
              'name': 'Some Game',
              'boxArtURL':
                  'https://static-cdn.jtvnw.net/ttv-boxart/2-285x380.jpg',
            },
            'owner': {'name': 'Some Publisher'},
            'imageURL': 'https://static-cdn.jtvnw.net/campaign2.png',
            'accountLinkURL': 'https://example.com/link',
            'detailsURL': 'https://example.com/details',
            'startAt': '2026-10-14T19:00:00Z',
            'endAt': '2026-11-15T18:59:59.999Z',
            'status': 'ACTIVE',
            'self': {'isAccountConnected': connected},
            'summary': {'isPermanentlyDismissible': true},
            'timeBasedDrops':
                drops ??
                [
                  _timedDrop(
                    id: 'drop-a',
                    name: 'Banner',
                    minutes: 60,
                    self: {
                      'currentMinutesWatched': 60,
                      'currentSubs': 0,
                      'currentTurboSubs': 0,
                      'hasPreconditionsMet': true,
                      'isClaimed': false,
                      'dropInstanceID': 'instance-a',
                    },
                  ),
                  _timedDrop(
                    id: 'drop-b',
                    name: 'Spray',
                    minutes: 120,
                    self: {
                      'currentMinutesWatched': 30,
                      'currentSubs': 0,
                      'currentTurboSubs': 0,
                      'hasPreconditionsMet': true,
                      'isClaimed': false,
                      'dropInstanceID': null,
                    },
                  ),
                  _timedDrop(
                    id: 'drop-c',
                    name: 'Skin',
                    minutes: 30,
                    self: {
                      'currentMinutesWatched': 30,
                      'currentSubs': 0,
                      'currentTurboSubs': 0,
                      'hasPreconditionsMet': true,
                      'isClaimed': true,
                      'dropInstanceID': null,
                    },
                  ),
                ],
          },
        ],
      },
    },
  },
};

Map<String, Object?> timedDropFixture({
  required String id,
  int minutes = 0,
  int subs = 0,
  int turbo = 0,
}) => _timedDrop(id: id, name: id, minutes: minutes, subs: subs, turbo: turbo);

Map<String, Object?> claimDropResponse({
  String status = 'ELIGIBLE_FOR_ALL',
  bool connected = true,
}) => {
  'data': {
    'claimDropRewards': {
      'dropInstanceID': 'instance-a',
      'status': status,
      'dropType': {
        'id': 'drop-a',
        'campaign': {'id': 'campaign-2'},
      },
      'isUserAccountConnected': connected,
    },
  },
};

Map<String, Object?> inventoryCampaign({
  String id = 'campaign-1',
  bool connected = true,
  int watched = 60,
  int required = 120,
  String? instance,
  bool claimed = false,
}) => {
  '__typename': 'DropCampaign',
  'id': id,
  'name': 'Season Rewards',
  'game': {
    'id': '18122',
    'name': 'World of Warcraft',
    'boxArtURL': 'https://static-cdn.jtvnw.net/ttv-boxart/18122-285x380.jpg',
  },
  'owner': {'name': 'Blizzard'},
  'imageURL': 'https://static-cdn.jtvnw.net/drops/campaign.png',
  'accountLinkURL': 'https://example.com/link',
  'detailsURL': 'https://www.twitch.tv/drops/campaigns?dropID=$id',
  'startAt': '2026-12-01T18:00:00Z',
  'endAt': '2026-12-31T18:00:00Z',
  'status': 'ACTIVE',
  'self': {'isAccountConnected': connected},
  'summary': {'isPermanentlyDismissible': false},
  'timeBasedDrops': [
    {
      '__typename': 'TimeBasedDrop',
      'id': '$id-drop',
      'name': 'Mount',
      'requiredMinutesWatched': required,
      'requiredSubs': 0,
      'requiredTurboSubs': 0,
      'benefitEdges': [
        {
          'benefit': {
            'id': 'benefit-1',
            'name': 'Golden Mount',
            'imageAssetURL': 'https://static-cdn.jtvnw.net/drops/mount.png',
          },
        },
      ],
      'self': {
        'currentMinutesWatched': watched,
        'currentSubs': 0,
        'hasPreconditionsMet': true,
        'isClaimed': claimed,
        'dropInstanceID': instance,
      },
    },
  ],
};

Map<String, Object?> inventoryResponse({
  List<Map<String, Object?>>? campaigns,
  List<Map<String, Object?>>? rewards,
}) => {
  'data': {
    'currentUser': {
      'id': '42',
      'inventory': {
        'gameEventDrops':
            rewards ??
            [
              {
                'isConnected': true,
                'lastAwardedAt': '2026-11-01T10:00:00Z',
                'totalCount': 1,
                'benefit': {
                  'id': 'old',
                  'name': 'Old Badge',
                  'game': {'id': '1', 'name': 'Old Game'},
                  'imageAssetURL': 'https://static-cdn.jtvnw.net/old.png',
                  'accountLinkURL': null,
                },
              },
              {
                'isConnected': false,
                'lastAwardedAt': '2026-12-10T10:00:00Z',
                'totalCount': 1,
                'benefit': {
                  'id': 'new',
                  'name': 'Pet',
                  'game': {'id': '18122', 'name': 'World of Warcraft'},
                  'imageAssetURL': 'https://static-cdn.jtvnw.net/pet.png',
                  'accountLinkURL': 'https://example.com/link',
                },
              },
            ],
        'dropCampaignsInProgress': campaigns ?? [inventoryCampaign()],
      },
    },
  },
};

Map<String, Object?> rewardCampaign({
  String id = 'reward-1',
  String name = 'Season Rewards',
  Map<String, Object?>? game = const {
    'id': '18122',
    'displayName': 'World of Warcraft',
  },
  int minutes = 120,
  int subs = 0,
}) => {
  'id': id,
  'name': name,
  'brand': 'Blizzard',
  'startsAt': '2026-12-01T00:00:00Z',
  'endsAt': '2026-12-31T00:00:00Z',
  'status': 'ACTIVE',
  'summary': 'Watch to earn',
  'instructions': '',
  'externalURL': 'https://example.com/$id',
  'aboutURL': 'https://example.com/about',
  'isSitewide': game == null,
  'game': game,
  'image': {'image1xURL': 'https://static-cdn.jtvnw.net/$id.png'},
  'unlockRequirements': {'subsGoal': subs, 'minuteWatchedGoal': minutes},
  'rewards': [
    {
      'id': '$id-reward',
      'name': 'Pet',
      'bannerImage': {'image1xURL': 'https://static-cdn.jtvnw.net/b.png'},
      'thumbnailImage': {'image1xURL': 'https://static-cdn.jtvnw.net/t.png'},
      'earnableUntil': '2026-12-31T00:00:00Z',
      'redemptionInstructions': '',
      'redemptionURL': 'https://example.com/redeem',
    },
  ],
};

Map<String, Object?> rewardCampaignsResponse([
  List<Map<String, Object?>>? campaigns,
]) => {
  'data': {
    'rewardCampaignsAvailableToUser':
        campaigns ??
        [
          rewardCampaign(),
          rewardCampaign(id: 'reward-2', game: null, minutes: 0, subs: 1),
        ],
  },
};

Map<String, Object?> dropSessionResponse({
  bool active = true,
  String channelId = '123',
  String dropId = 'drop-1',
  int minutes = 12,
}) => {
  'data': {
    'currentUser': {
      'dropCurrentSession': active
          ? {
              'channel': {'id': channelId, 'name': 'shroud'},
              'game': {'id': '18122', 'displayName': 'World of Warcraft'},
              'currentMinutesWatched': minutes,
              'requiredMinutesWatched': 60,
              'dropID': dropId,
            }
          : {
              'channel': null,
              'game': null,
              'currentMinutesWatched': 0,
              'requiredMinutesWatched': 0,
              'dropID': '',
            },
    },
  },
};
