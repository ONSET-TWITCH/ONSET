import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/apis/vod_download_service.dart';
import 'package:onset/models/vod.dart';

import '../fixtures/vod_responses.dart';

const _gql = 'https://gql.twitch.tv/gql';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late TwitchVodService service;
  late List<RequestOptions> gqlRequests;
  late List<RequestOptions> allRequests;

  setUp(() {
    dio = Dio(BaseOptions());
    adapter = DioAdapter(dio: dio);
    gqlRequests = [];
    allRequests = [];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          allRequests.add(options);
          if (options.uri.toString() == _gql) gqlRequests.add(options);
          handler.next(options);
        },
      ),
    );
    service = TwitchVodService(dio);
  });

  void reply(Object body) =>
      adapter.onPost(_gql, (s) => s.reply(200, body), data: Matchers.any);

  Map<String, dynamic> lastVariables() =>
      ((gqlRequests.last.data as Map)['variables'] as Map)
          .cast<String, dynamic>();

  group('getFollowedVideos', () {
    Map<String, Object?> user(String id, List<Map<String, Object?>> nodes) => {
      'id': id,
      'login': 'c$id',
      'displayName': 'C$id',
      'videos': {
        'edges': [
          for (final node in nodes) {'node': node},
        ],
      },
    };

    test('one request for many channels, newest first', () async {
      reply({
        'data': {
          'users': [
            user('42', [vodNodeArchive, vodNodeHighlightNoGame]),
            null,
            user('7', [
              {...vodNodeRecording, 'owner': null},
            ]),
          ],
        },
      });

      final videos = await service.getFollowedVideos(['42', '99', '7']);

      expect(gqlRequests, hasLength(1));
      expect(lastVariables()['ids'], ['42', '99', '7']);
      expect(videos.map((v) => v.id), [
        '1000000003',
        '1000000001',
        '1000000002',
      ]);
      expect(videos.first.ownerLogin, 'c7', reason: 'owner from the user');
    });

    test('an answer without users is an error, not no videos', () async {
      reply({'data': <String, Object?>{}});

      await expectLater(
        service.getFollowedVideos(['42']),
        throwsA(isA<VodApiException>()),
      );
    });

    test('nothing followed asks nothing', () async {
      expect(await service.getFollowedVideos([]), isEmpty);
      expect(gqlRequests, isEmpty);
    });

    test('ids that are not numeric are refused', () async {
      await expectLater(
        service.getFollowedVideos(['42', 'x"']),
        throwsArgumentError,
      );
    });

    test('many channels go in several requests', () async {
      reply({
        'data': {'users': <Object?>[]},
      });

      await service.getFollowedVideos([for (var i = 1; i <= 120; i++) '$i']);

      expect(gqlRequests, hasLength(3));
    });
  });

  group('getChannelVideos', () {
    test('asks for the 100 newest videos in one page (no cursor)', () async {
      reply(vodListResponse);

      await service.getChannelVideos(
        login: 'streamer',
        type: VodType.highlight,
      );

      expect(gqlRequests.last.headers['Client-ID'], isNotEmpty);
      expect(lastVariables(), {
        'login': 'streamer',
        'type': 'HIGHLIGHT',
        'first': 100,
      });
      expect(
        (gqlRequests.last.data as Map)['query'],
        isNot(contains('after')),
        reason: 'cursor paging is integrity-gated for anonymous clients',
      );
    });

    test('without a type, every kind of video, newest first', () async {
      reply(vodListResponse);

      await service.getChannelVideos(login: 'streamer');

      expect(lastVariables(), {
        'login': 'streamer',
        'type': null,
        'first': 100,
      });
    });

    test('skips a malformed node instead of failing the page', () async {
      reply({
        'data': {
          'user': {
            'id': '42',
            'login': 'streamer',
            'displayName': 'Streamer',
            'videos': {
              'edges': [
                {
                  'node': {'id': 'broken', 'lengthSeconds': null},
                },
                {'node': vodNodeArchive},
                'not a map',
              ],
            },
          },
        },
      });

      final page = await service.getChannelVideos(
        login: 'streamer',
        type: VodType.archive,
      );

      expect(page.items.map((v) => v.id), ['1000000001']);
    });

    test('parses the videos in order', () async {
      reply(vodListResponse);

      final page = await service.getChannelVideos(
        login: 'streamer',
        type: VodType.archive,
      );

      expect(page.items.map((v) => v.id), ['1000000001', '1000000003']);
      expect(page.hasMore, isTrue, reason: 'Twitch has older videos');
    });

    test('an empty list has nothing more', () async {
      reply(vodListEmptyResponse);

      final page = await service.getChannelVideos(
        login: 'streamer',
        type: VodType.upload,
      );

      expect(page.items, isEmpty);
      expect(page.hasMore, isFalse);
    });

    test('an unknown channel throws NotFoundException', () async {
      reply(vodListUnknownUserResponse);

      expect(
        () => service.getChannelVideos(login: 'nobody', type: VodType.archive),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('getVideo', () {
    test('returns the vod', () async {
      reply(vodDetailResponse);

      final vod = await service.getVideo('v1000000001');

      expect(vod?.id, '1000000001');
      expect(lastVariables(), {'id': '1000000001'});
    });

    test('returns null when the vod does not exist', () async {
      reply(vodMissingResponse);

      expect(await service.getVideo('123'), isNull);
    });

    test('a malformed video is a VodApiException', () async {
      reply({
        'data': {
          'video': {'id': '1', 'lengthSeconds': null},
        },
      });

      expect(() => service.getVideo('1'), throwsA(isA<VodApiException>()));
    });
  });

  group('getContentLabels', () {
    test("the video's own labels, as ids, anonymously", () async {
      reply({
        'data': {
          'video': {
            'contentClassificationLabels': [
              {'id': 'MatureGame', 'localizedName': 'Mature-rated game'},
              {'id': 'Gambling'},
              {'localizedName': 'no id'},
              'junk',
            ],
          },
        },
      });

      expect(await service.getContentLabels('v1000000001'), [
        'MatureGame',
        'Gambling',
      ]);
      expect(lastVariables(), {'id': '1000000001'});
      expect(
        (gqlRequests.last.data as Map)['query'],
        contains('contentClassificationLabels'),
      );
      expect(gqlRequests.last.headers['Authorization'], isNull);
    });

    test('no labels is an empty list', () async {
      reply({
        'data': {
          'video': {'contentClassificationLabels': []},
        },
      });
      expect(await service.getContentLabels('1'), isEmpty);
    });

    test('a missing video or an unreadable answer throws', () async {
      reply(vodMissingResponse);
      await expectLater(
        service.getContentLabels('1'),
        throwsA(isA<ApiException>()),
      );

      reply({
        'data': {
          'video': {'contentClassificationLabels': 'nope'},
        },
      });
      await expectLater(
        service.getContentLabels('1'),
        throwsA(isA<VodApiException>()),
      );
    });
  });

  group('getComments', () {
    test('sends the offset and parses the page in order', () async {
      reply(vodCommentsResponse);

      final page = await service.getComments(
        vodId: '1000000001',
        offsetSeconds: 3600,
      );

      expect(lastVariables(), {'id': '1000000001', 'offset': 3600});
      expect(page.comments.map((c) => c.id), ['comment-1', 'comment-2']);
      expect(page.hasNextPage, isTrue);
    });

    test('the last page says there is nothing more', () async {
      reply({
        'data': {
          'video': {
            'comments': {
              'edges': <Object>[],
              'pageInfo': {'hasNextPage': false},
            },
          },
        },
      });

      final page = await service.getComments(vodId: '1', offsetSeconds: 10);

      expect(page.comments, isEmpty);
      expect(page.hasNextPage, isFalse);
    });

    test('flags integrity failures', () async {
      reply(vodCommentsIntegrityResponse);

      expect(
        () => service.getComments(vodId: '1', offsetSeconds: 0),
        throwsA(
          isA<VodApiException>().having(
            (e) => e.isIntegrity,
            'integrity',
            true,
          ),
        ),
      );
    });

    test('other GQL errors are not integrity failures', () async {
      reply(vodCommentsServiceErrorResponse);

      expect(
        () => service.getComments(vodId: '1', offsetSeconds: 0),
        throwsA(
          isA<VodApiException>().having(
            (e) => e.isIntegrity,
            'integrity',
            false,
          ),
        ),
      );
    });
  });

  group('getMutedSegments', () {
    test('parses muted segments', () async {
      reply(vodMutedSegmentsResponse);

      final segments = await service.getMutedSegments('1000000001');

      expect(segments.map((s) => (s.offset, s.duration)), [
        (120, 360),
        (1800, 180),
      ]);
    });

    test('never throws', () async {
      reply(vodCommentsServiceErrorResponse);

      expect(await service.getMutedSegments('1'), isEmpty);
    });
  });

  group('getCollectionVideos', () {
    test('reads the videos in order and skips broken ones', () async {
      reply({
        'data': {
          'collection': {
            'items': {
              'edges': [
                {
                  'node': {
                    'id': '2',
                    'title': 'Second',
                    'lengthSeconds': 60,
                    'createdAt': '2026-01-01T00:00:00Z',
                    'viewCount': 1,
                    'owner': {'id': '1', 'login': 'a', 'displayName': 'A'},
                  },
                },
                {
                  'node': {'title': 'no id'},
                },
              ],
            },
          },
        },
      });

      final videos = await service.getCollectionVideos('abc');

      expect(videos.map((v) => v.id), ['2']);
    });

    test('never throws and refuses a bad id without asking', () async {
      reply(vodCommentsServiceErrorResponse);

      expect(await service.getCollectionVideos('abc'), isEmpty);
      final asked = gqlRequests.length;
      expect(await service.getCollectionVideos('bad/id'), isEmpty);
      expect(gqlRequests.length, asked);
    });
  });

  group('getChannelCollections', () {
    test('reads each collection with its first video and count', () async {
      reply({
        'data': {
          'user': {
            'collections': {
              'edges': [
                {
                  'node': {
                    'id': 'Ab_1',
                    'title': 'Speedruns',
                    'thumbnailURL': 'https://example.com/t.jpg',
                    'updatedAt': '2026-02-01T00:00:00Z',
                    'lengthSeconds': 7200,
                    'items': {
                      'totalCount': 12,
                      'edges': [
                        {
                          'node': {'id': '1000000009'},
                        },
                      ],
                    },
                  },
                },
                {
                  'node': {
                    'id': 'empty',
                    'title': 'Nothing',
                    'items': {'totalCount': 0, 'edges': <Object>[]},
                  },
                },
              ],
            },
          },
        },
      });

      final collections = await service.getChannelCollections('42');

      expect(collections, hasLength(1));
      final first = collections!.single;
      expect(first.id, 'Ab_1');
      expect(first.title, 'Speedruns');
      expect(first.itemCount, 12);
      expect(first.firstVideoId, '1000000009');
      expect(first.thumbnailUrl, 'https://example.com/t.jpg');
      expect(first.lengthSeconds, 7200);
      expect(
        (gqlRequests.last.data as Map)['operationName'],
        'ChannelCollections',
      );
      expect((gqlRequests.last.data as Map)['variables'], {'channelId': '42'});
    });

    test('answers null on any error and never asks for a bad id', () async {
      reply(vodCommentsServiceErrorResponse);

      expect(await service.getChannelCollections('42'), isNull);
      final asked = gqlRequests.length;
      expect(await service.getChannelCollections('4/2'), isNull);
      expect(gqlRequests.length, asked);
    });
  });

  group('getChapters', () {
    test('parses game chapters in order', () async {
      reply({
        'data': {
          'video': {
            'moments': {
              'edges': [
                {
                  'node': {
                    'positionMilliseconds': 600000,
                    'durationMilliseconds': 300000,
                    'details': {
                      'game': {'id': '2', 'displayName': 'Chess'},
                    },
                  },
                },
                {
                  'node': {
                    'positionMilliseconds': 0,
                    'durationMilliseconds': 600000,
                    'details': {
                      'game': {'id': '1', 'displayName': 'Just Chatting'},
                    },
                  },
                },
                {'node': 'broken'},
              ],
            },
          },
        },
      });

      final chapters = await service.getChapters('v1000000001');

      expect(chapters.map((c) => c.title), ['Just Chatting', 'Chess']);
      expect(chapters.last.start, const Duration(minutes: 10));
      expect(gqlRequests.single.data['variables'], {'id': '1000000001'});
    });

    test('never throws', () async {
      reply(vodCommentsServiceErrorResponse);

      expect(await service.getChapters('1'), isEmpty);
    });
  });

  group('getVodUsherUrl', () {
    test('builds the usher vod url with the exact parameters', () async {
      reply(vodTokenResponse);

      final url = await service.getVodUsherUrl(vodId: 'v1000000001');
      final uri = Uri.parse(url);

      expect(uri.host, 'usher.ttvnw.net');
      expect(uri.path, '/vod/1000000001.m3u8');
      expect(uri.queryParameters.keys.toSet(), {
        'allow_source',
        'allow_audio_only',
        'supported_codecs',
        'playlist_include_framerate',
        'p',
        'sig',
        'token',
      });
      expect(uri.queryParameters['sig'], 'vodsig');
      expect(uri.queryParameters['token'], vodTokenValue);
      expect(url, contains('supported_codecs=av1%2Ch265%2Ch264'));
      expect(lastVariables()['id'], '1000000001');
      expect(
        (gqlRequests.last.data as Map)['query'],
        contains('playerType: "site"'),
      );
    });

    test('reuses a valid token and can force a fresh one', () async {
      reply(vodTokenResponse);

      await service.getVodUsherUrl(vodId: '1000000001');
      await service.getVodUsherUrl(vodId: '1000000001');
      expect(gqlRequests, hasLength(1));

      await service.getVodUsherUrl(vodId: '1000000001', forceFreshToken: true);
      expect(gqlRequests, hasLength(2));
    });

    test('a forbidden token retries anonymously and throws when still forbidden',
        () async {
      reply(vodTokenForbiddenResponse);

      await expectLater(
        service.getVodUsherUrl(vodId: '1000000001'),
        throwsA(isA<VodForbiddenException>()),
      );
      expect(gqlRequests, hasLength(3));
    });

    test('a forbidden token retries anonymously and succeeds when free',
        () async {
      var calls = 0;
      final seqDio = Dio(BaseOptions());
      final seqRequests = <RequestOptions>[];
      seqDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            seqRequests.add(o);
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: 200,
                data: ++calls == 1
                    ? vodTokenForbiddenResponse
                    : vodTokenResponse,
              ),
            );
          },
        ),
      );
      final seqService = TwitchVodService(seqDio);

      final url = await seqService.getVodUsherUrl(vodId: '1000000001');
      expect(Uri.parse(url).host, 'usher.ttvnw.net');
      expect(seqRequests, hasLength(2));
    });

    test('a subscriber-only vod falls back to the cdn, not forbidden', () async {
      final seqDio = Dio(BaseOptions());
      seqDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            final body = o.method == 'POST' ? '${o.data}' : '';
            if (o.method == 'HEAD') {
              h.resolve(Response(requestOptions: o, statusCode: 200));
            } else if (body.contains('VodMeta')) {
              h.resolve(
                Response(requestOptions: o, statusCode: 200, data: vodMetaResponse),
              );
            } else {
              h.resolve(
                Response(
                  requestOptions: o,
                  statusCode: 200,
                  data: vodTokenSubOnlyResponse,
                ),
              );
            }
          },
        ),
      );
      final seqService = TwitchVodService(seqDio);

      final url = await seqService.getVodUsherUrl(vodId: '1000000001');
      expect(
        url,
        'https://d3stzm2eumvgb4.cloudfront.net/abc_streamer_1/chunked/index-dvr.m3u8',
      );
      await expectLater(
        seqService.getVodUsherUrl(vodId: '1000000001', ownAccessOnly: true),
        throwsA(isA<VodForbiddenException>()),
      );
      await expectLater(
        VodDownloadService(seqDio, seqService).qualities('1000000001'),
        throwsA(
          isA<VodUnavailableException>().having(
            (e) => e.problem,
            'problem',
            VodPlaybackProblem.subscriberOnly,
          ),
        ),
      );
    });

    test('a subscriber-only highlight uses the highlight cdn path', () async {
      final seqDio = Dio(BaseOptions());
      seqDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            final body = o.method == 'POST' ? '${o.data}' : '';
            if (o.method == 'HEAD') {
              final ok = o.uri.path.contains('/highlight-1000000001.m3u8');
              h.resolve(Response(requestOptions: o, statusCode: ok ? 200 : 404));
            } else if (body.contains('VodMeta')) {
              h.resolve(
                Response(
                  requestOptions: o,
                  statusCode: 200,
                  data: vodMetaHighlightResponse,
                ),
              );
            } else {
              h.resolve(
                Response(
                  requestOptions: o,
                  statusCode: 200,
                  data: vodTokenSubOnlyResponse,
                ),
              );
            }
          },
        ),
      );
      final seqService = TwitchVodService(seqDio);

      final url = await seqService.getVodUsherUrl(vodId: '1000000001');
      expect(
        url,
        'https://d3stzm2eumvgb4.cloudfront.net/abc_streamer_1/chunked/highlight-1000000001.m3u8',
      );
    });

    test('a preload is what the player then gets, in one request', () async {
      reply(vodTokenResponse);

      final preload = service.preloadToken('v1000000001');
      final url = await service.getVodUsherUrl(vodId: '1000000001');
      await preload;
      await service.getVodUsherUrl(vodId: '1000000001');

      expect(Uri.parse(url).queryParameters['token'], vodTokenValue);
      expect(gqlRequests, hasLength(1));
    });

    test('a preload never throws', () async {
      adapter.onPost(
        _gql,
        (s) => s.reply(500, {'error': 'boom'}),
        data: Matchers.any,
      );
      await expectLater(service.preloadToken('1000000001'), completes);
      await expectLater(service.preloadToken('not an id'), completes);
    });

    test('a refused token is never kept for the next try', () async {
      reply(vodTokenForbiddenResponse);

      for (var i = 0; i < 2; i++) {
        await expectLater(
          service.getVodUsherUrl(vodId: '1000000001'),
          throwsA(isA<VodForbiddenException>()),
        );
      }
      expect(gqlRequests, hasLength(6));
    });

    test('a token usher refused can be forgotten', () async {
      reply(vodTokenResponse);
      await service.getVodUsherUrl(vodId: '1000000001');

      service.invalidateToken('v1000000001');
      await service.getVodUsherUrl(vodId: '1000000001');

      expect(gqlRequests, hasLength(2));
    });

    test('a missing token throws ApiException', () async {
      reply({
        'data': {'videoPlaybackAccessToken': null},
      });

      expect(
        () => service.getVodUsherUrl(vodId: '1000000001'),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('getVodUsherUrl with the viewer\'s web token', () {
    late Dio authDio;
    late TwitchVodService authService;
    late List<RequestOptions> sent;

    /// What GQL answers: [onAuthed] for a request carrying an
    /// Authorization header, the anonymous token otherwise.
    late void Function(RequestOptions, RequestInterceptorHandler) onAuthed;

    Response<Object?> ok(RequestOptions o, Object body) =>
        Response(requestOptions: o, statusCode: 200, data: body);

    DioException status(RequestOptions o, int code) => DioException(
      requestOptions: o,
      response: Response(requestOptions: o, statusCode: code),
      type: DioExceptionType.badResponse,
    );

    String? auth(RequestOptions o) => o.headers['Authorization'] as String?;

    setUp(() {
      sent = [];
      onAuthed = (o, h) => h.resolve(ok(o, vodTokenAuthResponse));
      authDio = Dio(BaseOptions());
      authDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            sent.add(o);
            if (o.uri.host != 'gql.twitch.tv') {
              h.resolve(ok(o, '#EXTM3U\n'));
            } else if (auth(o) != null) {
              onAuthed(o, h);
            } else {
              h.resolve(ok(o, vodTokenResponse));
            }
          },
        ),
      );
      authService = TwitchVodService(authDio);
    });

    String tokenOf(String url) => Uri.parse(url).queryParameters['token']!;

    test('asks as the viewer, only on gql.twitch.tv', () async {
      authService.webToken = () => 'webtok';

      final url = await authService.getVodUsherUrl(vodId: '1000000001');

      expect(sent, hasLength(1));
      expect(sent.single.uri.toString(), _gql);
      expect(auth(sent.single), 'OAuth webtok');
      expect(tokenOf(url), vodTokenAuthValue);
      expect(Uri.parse(url).queryParameters['sig'], 'authsig');

      // Nothing else this service sends carries it, usher included.
      await authService.diagnoseVodPlaylist(url);
      await authService.getMutedSegments('1000000001');
      for (final o in sent.skip(1)) {
        expect(auth(o), isNull, reason: o.uri.toString());
      }
      expect(sent.map((o) => o.uri.host), contains('usher.ttvnw.net'));
    });

    test('no web token, or an empty one: anonymous as before', () async {
      authService.webToken = () => null;
      expect(
        tokenOf(await authService.getVodUsherUrl(vodId: '1000000001')),
        vodTokenValue,
      );
      authService.webToken = () => '';
      await authService.getVodUsherUrl(vodId: '1000000002');
      expect(sent.map(auth), everyElement(isNull));
    });

    test('a refused web token renews it and plays anonymously', () async {
      var renewals = 0;
      authService
        ..webToken = (() => 'stale')
        ..onWebTokenRejected = () async {
          renewals++;
          return 'fresh';
        };
      onAuthed = (o, h) => h.reject(status(o, 401));

      final url = await authService.getVodUsherUrl(vodId: '1000000001');

      expect(tokenOf(url), vodTokenValue);
      expect(renewals, 1);
      expect(sent.map(auth), ['OAuth stale', null]);
    });

    test('a failed renewal never surfaces', () async {
      authService
        ..webToken = (() => 'stale')
        ..onWebTokenRejected = () async => throw StateError('no page');
      onAuthed = (o, h) => h.reject(status(o, 401));

      expect(
        tokenOf(await authService.getVodUsherUrl(vodId: '1000000001')),
        vodTokenValue,
      );
    });

    test('a forbidden reply or a GQL error falls back anonymously', () async {
      authService.webToken = () => 'webtok';
      onAuthed = (o, h) => h.reject(status(o, 403));
      expect(
        tokenOf(await authService.getVodUsherUrl(vodId: '1000000001')),
        vodTokenValue,
      );

      onAuthed = (o, h) => h.resolve(
        ok(o, {
          'errors': [
            {'message': 'unauthorized'},
          ],
        }),
      );
      expect(
        tokenOf(await authService.getVodUsherUrl(vodId: '1000000002')),
        vodTokenValue,
      );
    });

    test('a server error on the viewer\'s request falls back too', () async {
      authService.webToken = () => 'webtok';
      onAuthed = (o, h) => h.reject(status(o, 500));

      expect(
        tokenOf(await authService.getVodUsherUrl(vodId: '1000000001')),
        vodTokenValue,
      );
      expect(sent.map(auth), ['OAuth webtok', null]);
    });

    test(
      'a web token refused once is not sent again until it changes',
      () async {
        String? token = 'stale';
        authService.webToken = () => token;
        onAuthed = (o, h) => h.reject(status(o, 401));

        await authService.getVodUsherUrl(vodId: '1000000001');
        await authService.getVodUsherUrl(vodId: '1000000002');
        expect(sent.map(auth), ['OAuth stale', null, null]);

        token = 'fresh';
        onAuthed = (o, h) => h.resolve(ok(o, vodTokenAuthResponse));
        await authService.getVodUsherUrl(vodId: '1000000003');
        expect(auth(sent.last), 'OAuth fresh');
      },
    );

    test('the player can ask for the anonymous token on purpose', () async {
      authService.webToken = () => 'webtok';

      final url = await authService.getVodUsherUrl(
        vodId: '1000000001',
        anonymous: true,
      );

      expect(tokenOf(url), vodTokenValue);
      expect(sent.map(auth), [null]);
    });

    test('a network failure is not an auth failure: it throws', () async {
      authService.webToken = () => 'webtok';
      onAuthed = (o, h) => h.reject(
        DioException.connectionError(requestOptions: o, reason: 'offline'),
      );

      await expectLater(
        authService.getVodUsherUrl(vodId: '1000000001'),
        throwsA(isA<NetworkException>()),
      );
      expect(sent.map(auth), ['OAuth webtok'], reason: 'no anonymous retry');
    });

    test('a connection dropped on the viewer\'s request falls back '
        'anonymously, as it always did', () async {
      authService.webToken = () => 'webtok';
      onAuthed = (o, h) => h.reject(
        DioException(
          requestOptions: o,
          error: const SocketException('Connection reset by peer'),
        ),
      );

      final url = await authService.getVodUsherUrl(vodId: '1000000001');

      expect(tokenOf(url), vodTokenValue);
      expect(sent.map(auth), ['OAuth webtok', null]);
    });

    test("forgetting a vod's token forgets the viewer's too", () async {
      authService.webToken = () => 'webtok';
      await authService.getVodUsherUrl(vodId: '1000000001');

      authService.invalidateToken('1000000001');
      await authService.getVodUsherUrl(vodId: '1000000001');

      expect(sent.map(auth), ['OAuth webtok', 'OAuth webtok']);
    });

    test('tokens are cached per viewer, never shared', () async {
      String? token = 'alice';
      authService.webToken = () => token;

      await authService.getVodUsherUrl(vodId: '1000000001');
      await authService.getVodUsherUrl(vodId: '1000000001');
      expect(sent, hasLength(1), reason: 'same viewer: cached');

      token = 'bob';
      await authService.getVodUsherUrl(vodId: '1000000001');
      expect(auth(sent.last), 'OAuth bob');

      token = null;
      final anonymous = await authService.getVodUsherUrl(vodId: '1000000001');
      expect(auth(sent.last), isNull);
      expect(tokenOf(anonymous), vodTokenValue);
      expect(sent, hasLength(3));

      token = 'alice';
      await authService.getVodUsherUrl(
        vodId: '1000000001',
        forceFreshToken: true,
      );
      expect(sent, hasLength(4), reason: 'a forced refresh asks again');
      expect(auth(sent.last), 'OAuth alice');
    });
  });

  group('normalizeVodId', () {
    test('strips a leading v', () {
      expect(TwitchVodService.normalizeVodId('v123'), '123');
      expect(TwitchVodService.normalizeVodId('123'), '123');
    });

    test('tryNormalizeVodId returns null for untrusted input', () {
      expect(TwitchVodService.tryNormalizeVodId('v42'), '42');
      expect(TwitchVodService.tryNormalizeVodId('../1'), isNull);
      expect(TwitchVodService.tryNormalizeVodId(''), isNull);
    });

    test('rejects anything that is not a numeric id', () {
      for (final bad in ['12a', '../1', '', 'v', '1' * 21, '1 2']) {
        expect(
          () => TwitchVodService.normalizeVodId(bad),
          throwsArgumentError,
          reason: bad,
        );
      }
    });
  });

  group('diagnoseVodPlaylist', () {
    const url = 'https://usher.ttvnw.net/vod/1000000001.m3u8?x=1';

    test('a playable playlist has no problem', () async {
      adapter.onGet(url, (s) => s.reply(200, '#EXTM3U\n'));

      expect(await service.diagnoseVodPlaylist(url), isNull);
    });

    test('maps usher error codes', () async {
      adapter.onGet(url, (s) => s.reply(403, usherRestrictedBody));
      expect(
        await service.diagnoseVodPlaylist(url),
        VodPlaybackProblem.subscriberOnly,
      );

      adapter.onGet(url, (s) => s.reply(403, usherGeoBlockedBody));
      expect(
        await service.diagnoseVodPlaylist(url),
        VodPlaybackProblem.geoBlocked,
      );

      adapter.onGet(url, (s) => s.reply(404, 'not found'));
      expect(
        await service.diagnoseVodPlaylist(url),
        VodPlaybackProblem.notFound,
      );
    });

    test('maps the proxy, Wi-Fi and device refusals', () async {
      for (final (code, problem) in [
        ('anonymizer_blocked', VodPlaybackProblem.proxyDetected),
        ('cellular_geoblocked', VodPlaybackProblem.wifiRequired),
        ('no_cdm_specified', VodPlaybackProblem.unsupportedDevice),
      ]) {
        adapter.onGet(
          url,
          (s) => s.reply(403, [
            {'error': 'Refused', 'error_code': code, 'type': 'error'},
          ]),
        );
        expect(await service.diagnoseVodPlaylist(url), problem, reason: code);
      }
    });

    test('never fetches anything but usher', () async {
      expect(
        await service.diagnoseVodPlaylist('https://evil.example/vod/1.m3u8'),
        VodPlaybackProblem.unknown,
      );
      expect(
        await service.diagnoseVodPlaylist(
          'https://usher.ttvnw.net@evil.example/vod/1.m3u8',
        ),
        VodPlaybackProblem.unknown,
      );
      expect(allRequests, isEmpty, reason: 'no request may leave');
    });

    test('a network failure is unknown, never a throw', () async {
      adapter.onGet(
        url,
        (s) => s.throws(
          0,
          DioException.connectionError(
            requestOptions: RequestOptions(path: url),
            reason: 'offline',
          ),
        ),
      );

      expect(
        await service.diagnoseVodPlaylist(url),
        VodPlaybackProblem.unknown,
      );
    });
  });

  group('getLiveArchive', () {
    test('the broadcast and the video it is recording into', () async {
      reply(liveArchiveRecordingResponse);

      final archive = await service.getLiveArchive('Streamer');

      expect(archive?.streamId, '319796132854');
      expect(archive?.vodId, '2961346106');
      expect(lastVariables(), {'login': 'streamer'});
    });

    test('no video while the archive is not recording', () async {
      for (final body in [
        liveArchiveRecordedResponse,
        liveArchiveNoVodsResponse,
      ]) {
        reply(body);
        final archive = await service.getLiveArchive('streamer');
        expect(archive?.streamId, '319796132854');
        expect(archive?.vodId, isNull);
      }
    });

    test('null when the channel is offline', () async {
      reply(liveArchiveOfflineResponse);

      expect(await service.getLiveArchive('streamer'), isNull);
    });

    test('never asks for a login that is not one', () async {
      expect(await service.getLiveArchive('a b/c'), isNull);
      expect(allRequests, isEmpty);
    });
  });

  group('openRecordingPlaylist', () {
    const url = 'https://usher.ttvnw.net/vod/2961346106.m3u8?sig=x&token=y';
    const audio =
        'https://d1m7jfoe9zdc1j.cloudfront.net/abc_streamer_1/audio_only/index-dvr.m3u8';
    const m3u8 = {
      Headers.contentTypeHeader: ['application/vnd.apple.mpegurl'],
    };

    test('reads the length from the lightest playlist\'s head', () async {
      adapter
        ..onGet(
          url,
          (s) => s.reply(200, recordingMasterPlaylist, headers: m3u8),
        )
        ..onGet(audio, (s) => s.reply(206, recordingMediaHead, headers: m3u8));

      final playlist = await service.openRecordingPlaylist(url);

      expect(playlist?.mediaUrl, audio);
      expect(
        playlist?.length,
        const Duration(seconds: 105663, milliseconds: 783),
      );
      final ranged = allRequests.last;
      expect(ranged.uri.toString(), audio);
      expect(ranged.headers['Range'], 'bytes=0-2047');
    });

    test('null when usher refuses the video', () async {
      adapter.onGet(url, (s) => s.reply(403, usherRestrictedBody));

      expect(await service.openRecordingPlaylist(url), isNull);
      expect(allRequests, hasLength(1));
    });

    test('null when the head has no length', () async {
      adapter
        ..onGet(
          url,
          (s) => s.reply(200, recordingMasterPlaylist, headers: m3u8),
        )
        ..onGet(
          audio,
          (s) => s.reply(206, '#EXTM3U\n#EXTINF:10.000,\n0.ts', headers: m3u8),
        );

      expect(await service.openRecordingPlaylist(url), isNull);
    });

    test('never fetches anything but usher, then https', () async {
      expect(
        await service.openRecordingPlaylist('https://evil.example/vod/1.m3u8'),
        isNull,
      );
      adapter.onGet(
        url,
        (s) => s.reply(
          200,
          '#EXTM3U\nhttp://plain.example/a.m3u8\n',
          headers: m3u8,
        ),
      );
      expect(await service.openRecordingPlaylist(url), isNull);
      expect(allRequests, hasLength(1));
    });

    test('a network failure is null, never a throw', () async {
      adapter.onGet(
        url,
        (s) => s.throws(
          0,
          DioException.connectionError(
            requestOptions: RequestOptions(path: url),
            reason: 'offline',
          ),
        ),
      );

      expect(await service.openRecordingPlaylist(url), isNull);
    });

    test('the length again, from the same playlist', () async {
      adapter.onGet(
        audio,
        (s) => s.reply(206, recordingMediaHead, headers: m3u8),
      );

      expect(
        await service.recordingLength(audio),
        const Duration(seconds: 105663, milliseconds: 783),
      );
      expect(await service.recordingLength('http://plain.example/a'), isNull);
    });
  });

  group('getCategoryVideos', () {
    test('a category\'s most viewed videos, with their owners', () async {
      reply({
        'data': {
          'game': {
            'id': '32982',
            'videos': {
              'edges': [
                {
                  'node': {
                    'id': '9',
                    'title': 'Heist',
                    'lengthSeconds': 3600,
                    'createdAt': '2026-10-10T10:00:00Z',
                    'viewCount': 5,
                    'broadcastType': 'ARCHIVE',
                    'owner': {
                      'id': '42',
                      'login': 'streamer',
                      'displayName': 'Streamer',
                    },
                  },
                },
              ],
              'pageInfo': {'hasNextPage': false},
            },
          },
        },
      });

      final page = await service.getCategoryVideos('32982');

      expect(page.items.single.ownerLogin, 'streamer');
      expect(lastVariables(), {'id': '32982', 'first': 100, 'sort': 'VIEWS'});
    });

    test('a bad id never reaches the network', () async {
      expect(() => service.getCategoryVideos('x'), throwsArgumentError);
    });

    test('videos that all fail to read, or none sent, are an error', () async {
      reply({
        'data': {
          'game': {
            'id': '1',
            'videos': {
              'edges': [
                {
                  'node': {'id': 'x'},
                },
              ],
            },
          },
        },
      });
      await expectLater(
        service.getCategoryVideos('1'),
        throwsA(isA<VodApiException>()),
      );

      reply({
        'data': {
          'game': {'id': '1', 'videos': null},
        },
      });
      await expectLater(
        service.getCategoryVideos('1'),
        throwsA(isA<VodApiException>()),
      );
    });
  });

  group('firstVideoOfCollection', () {
    test("the first video's id, anonymously", () async {
      reply({
        'data': {
          'collection': {
            'items': {
              'edges': [
                {
                  'node': {'id': '1000000009'},
                },
              ],
            },
          },
        },
      });

      expect(await service.firstVideoOfCollection('Ab_1-x'), '1000000009');
      expect(lastVariables(), {'id': 'Ab_1-x'});
      expect((gqlRequests.last.data as Map)['query'], contains('collection('));
      expect(gqlRequests.last.headers['Authorization'], isNull);
    });

    test('an empty, missing or unreadable collection is null', () async {
      for (final body in [
        {
          'data': {
            'collection': {
              'items': {'edges': <Object>[]},
            },
          },
        },
        {
          'data': {'collection': null},
        },
        {
          'errors': [
            {'message': 'boom'},
          ],
        },
        {'data': 'junk'},
      ]) {
        reply(body);
        expect(await service.firstVideoOfCollection('a'), isNull);
      }
    });

    test('a malformed id is never sent', () async {
      expect(await service.firstVideoOfCollection('a/b'), isNull);
      expect(gqlRequests, isEmpty);
    });
  });

  group('paid promotion', () {
    test('a stream that discloses it', () async {
      reply({
        'data': {
          'user': {
            'id': '42',
            'stream': {
              'contentPolicyProperties': {'hasBrandedContent': true},
            },
          },
        },
      });
      expect(await service.streamHasPaidPromotion('42'), isTrue);
      expect(lastVariables(), {'channelId': '42'});
      expect(gqlRequests.last.headers['Authorization'], isNull);
    });

    test('a video that discloses it', () async {
      reply({
        'data': {
          'video': {
            'contentPolicyProperties': {'hasBrandedContent': true},
          },
        },
      });
      expect(await service.vodHasPaidPromotion('v1000000001'), isTrue);
      expect(lastVariables(), {'vodId': '1000000001'});
    });

    test('anything else is false, never an error', () async {
      for (final body in [
        {
          'data': {
            'user': {'stream': null},
          },
        },
        {
          'errors': [
            {'message': 'Cannot query field'},
          ],
        },
        {'data': 'junk'},
      ]) {
        reply(body);
        expect(await service.streamHasPaidPromotion('42'), isFalse);
        expect(await service.vodHasPaidPromotion('1'), isFalse);
      }
      expect(await service.streamHasPaidPromotion('x y'), isFalse);
    });
  });
}
