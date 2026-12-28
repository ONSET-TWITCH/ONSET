import 'package:onset/apis/twitch_points_service.dart';
import 'package:onset/models/community_points.dart';

class BonusCollector {
  BonusCollector({
    required TwitchPointsService pointsService,
    required String channelId,
    required String channelLogin,
    required String? Function() token,
    required bool Function() enabled,
  }) : _pointsService = pointsService,
       _channelId = channelId,
       _channelLogin = channelLogin,
       _token = token,
       _enabled = enabled;

  final TwitchPointsService _pointsService;
  final String _channelId;
  final String _channelLogin;
  final String? Function() _token;
  final bool Function() _enabled;
  String? _refusedClaimId;

  Future<void> collect() async {
    final token = _token();
    if (token == null || token.isEmpty || !_enabled()) return;
    final points = await _pointsService.fetchContext(
      userLogin: _channelLogin,
      authToken: token,
    );
    final claimId = points.availableClaimId;
    if (claimId == null || claimId == _refusedClaimId || !_enabled()) return;
    final result = PointsActionResult.fromError(
      await _pointsService.claimBonus(
        channelId: _channelId,
        claimId: claimId,
        authToken: token,
      ),
    );
    if (result.status == PointsActionStatus.integrityRefused ||
        result.status == PointsActionStatus.tvSessionRefused) {
      _refusedClaimId = claimId;
    }
  }
}
