import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class IvsSurface extends StatelessWidget {
  const IvsSurface({super.key, required this.id});

  static const viewType = 'onset/ivs-view';

  final int id;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return Texture(textureId: id);
    }
    return MetaData(
      behavior: HitTestBehavior.opaque,
      child: IgnorePointer(
        child: UiKitView(
          key: ValueKey(id),
          viewType: viewType,
          creationParams: {'id': id},
          creationParamsCodec: const StandardMessageCodec(),
        ),
      ),
    );
  }
}
