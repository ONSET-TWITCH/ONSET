import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart' hide when;
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_api.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/models/user.dart';
import 'package:onset/screens/channel/followed_live.dart';
import 'package:onset/screens/settings/stores/auth_store.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/settings/stores/user_store.dart';
import 'package:provider/provider.dart';

class _Api extends Mock implements TwitchApi {}

class _Auth extends Mock implements AuthStore {}

class _User extends Mock implements UserStore {}

StreamTwitch _stream(String id) =>
    StreamTwitch(id, 'c$id', 'C$id', '1', 'Game', 'Title', 10, '', '');

void main() {
  late _Api api;
  late _Auth auth;
  late _User user;
  late SettingsStore settings;

  setUp(() {
    api = _Api();
    auth = _Auth();
    user = _User();
    settings = SettingsStore.fromJson({
      'pinnedChannelIds': ['3'],
    });
    when(() => auth.user).thenReturn(user);
    when(() => user.blockedUsers).thenReturn(ObservableList());
    when(
      () => api.getStreamsByIds(userIds: any(named: 'userIds')),
    ).thenAnswer((_) async => StreamsTwitch([_stream('3')], {}));
    when(
      () => api.getFollowedStreams(
        id: any(named: 'id'),
        cursor: any(named: 'cursor'),
      ),
    ).thenAnswer(
      (_) async =>
          StreamsTwitch([_stream('1'), _stream('2'), _stream('3')], {}),
    );
  });

  void logIn(String? id) {
    when(() => auth.isLoggedIn).thenReturn(id != null);
    when(() => user.details).thenReturn(
      id == null ? null : UserTwitch(id, 'viewer$id', 'Viewer$id', ''),
    );
  }

  Future<BuildContext> pump(WidgetTester tester) async {
    late BuildContext found;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<TwitchApi>.value(value: api),
          Provider<AuthStore>.value(value: auth),
          Provider<SettingsStore>.value(value: settings),
        ],
        child: Builder(
          builder: (context) {
            found = context;
            return const SizedBox();
          },
        ),
      ),
    );
    return found;
  }

  testWidgets("the drawer's list, kept between players, fresh again when old", (
    tester,
  ) async {
    logIn('10');
    var context = await pump(tester);
    expect(followedLive(context), isEmpty);
    await tester.pump();
    expect(followedLive(context).map((s) => s.userId), ['3', '1', '2']);

    await tester.pumpWidget(const SizedBox());
    context = await pump(tester);
    expect(followedLive(context), hasLength(3));
    verify(() => api.getFollowedStreams(id: '10')).called(1);

    withClock(Clock.fixed(DateTime.now().add(const Duration(minutes: 6))), () {
      followedLive(context);
      followedLive(context);
    });
    await tester.pump();
    verify(() => api.getFollowedStreams(id: '10')).called(1);
    expect(followedLive(context), hasLength(3));

    logIn('11');
    followedLive(context);
    await tester.pump();
    expect(followedLive(context), hasLength(3));
    verify(() => api.getFollowedStreams(id: '11')).called(1);

    logIn(null);
    expect(followedLive(context), isEmpty);
    await tester.pump();
    verifyNever(
      () => api.getFollowedStreams(
        id: any(named: 'id'),
        cursor: any(named: 'cursor'),
      ),
    );
  });
}
