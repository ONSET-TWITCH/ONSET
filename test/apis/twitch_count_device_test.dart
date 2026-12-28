import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/apis/twitch_api.dart';
import 'package:onset/apis/twitch_auth_interceptor.dart';
import 'package:onset/apis/unauthorized_interceptor.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late List<RequestOptions> sent;

  setUp(() {
    dio = Dio(BaseOptions());
    adapter = DioAdapter(dio: dio);
    sent = [];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          sent.add(options);
          handler.next(options);
        },
      ),
    );
  });

  TwitchApi api(String proxy) =>
      TwitchApi(dio, appClientId: 'app', tokenProxyUrl: proxy);

  test('sends the system, the version and the gap, and nothing else', () async {
    const url =
        'https://onset-token.example.workers.dev/usage'
        '?os=android&version=1.3.4&gap=3';
    adapter.onPost(url, (server) => server.reply(204, null));
    await api(
      'https://onset-token.example.workers.dev/',
    ).countDevice(os: 'android', version: '1.3.4', gap: 3);

    final request = sent.single;
    expect(request.uri.toString(), url);
    expect(request.method, 'POST');
    expect(request.data, isNull);
    expect(request.followRedirects, isFalse);
    expect(request.extra[UnauthorizedInterceptor.quiet], isTrue);
    expect(request.extra[TwitchAuthInterceptor.noSessionHeaders], isTrue);
  });

  test('a build without a server sends nothing', () async {
    await expectLater(
      api('').countDevice(os: 'android', version: '1.3.4', gap: 0),
      throwsA(isA<ApiException>()),
    );
    expect(sent, isEmpty);
  });
}
