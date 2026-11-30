class AndroidTouchPoint {
  AndroidTouchPoint._();

  static const String _featureTouchscreen = 'android.hardware.touchscreen';
  static const String _featureFakeTouch = 'android.hardware.faketouch';
  static const String _featureMultitouch = 'android.hardware.touchscreen.multitouch';
  static const String _featureMultitouchDistinct =
      'android.hardware.touchscreen.multitouch.distinct';
  static const String _featureMultitouchJazzhand =
      'android.hardware.touchscreen.multitouch.jazzhand';

  static int androidTouchPointsFromSystemFeatures(Set<String> features) {
    if (features.contains(_featureMultitouchJazzhand)) {
      return 5;
    }
    if (features.contains(_featureMultitouchDistinct)) {
      return 2;
    }
    if (features.contains(_featureMultitouch)) {
      return 2;
    }
    if (features.contains(_featureTouchscreen)) {
      return 1;
    }

    return 0;
  }

  static bool androidHasTouchScreen(Set<String> features) {
    return features.contains(_featureTouchscreen) ||
        features.contains(_featureFakeTouch);
  }
}
