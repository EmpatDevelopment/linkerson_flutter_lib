import 'dart:ui' as ui;

class FingerprintScreenInfo {
  final int widthDevicePx;
  final int heightDevicePx;
  final int widthCssPx;
  final int heightCssPx;
  final double pixelRatio;
  final double shortestSide;

  const FingerprintScreenInfo({
    required this.widthDevicePx,
    required this.heightDevicePx,
    required this.widthCssPx,
    required this.heightCssPx,
    required this.pixelRatio,
    required this.shortestSide,
  });

  FingerprintScreenInfo.empty()
    : widthDevicePx = 0,
      heightDevicePx = 0,
      widthCssPx = 0,
      heightCssPx = 0,
      pixelRatio = 1,
      shortestSide = 0;

  static Future<FingerprintScreenInfo> collect() async {
    final dispatcher = ui.PlatformDispatcher.instance;
    final view = dispatcher.implicitView;

    if (view == null) {
      return FingerprintScreenInfo.empty();
    }

    final devicePixelRatio = view.devicePixelRatio;
    final physicalSize = view.physicalSize;
    final logicalSize = physicalSize / devicePixelRatio;

    return FingerprintScreenInfo(
      widthDevicePx: physicalSize.width.round(),
      heightDevicePx: physicalSize.height.round(),
      widthCssPx: logicalSize.width.round(),
      heightCssPx: logicalSize.height.round(),
      pixelRatio: devicePixelRatio,
      shortestSide: logicalSize.shortestSide,
    );
  }
}
