import 'package:linkerson_flutter_lib/src/core/utils/shared_preferences_consts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

abstract class LinksLocalDatasource {
  Future<bool> isFirstLaunch();
  Future<void> markFirstLaunchCompleted();

  /// Returns the device ID from secure storage,
  /// or generates and saves a new one if missing.
  Future<String> getOrCreateDeviceId();
}

class LinksLocalDatasourceImpl implements LinksLocalDatasource {
  LinksLocalDatasourceImpl({
    required this.sharedPrefs,
    required this.secureStorage,
  });

  final Future<SharedPreferences> sharedPrefs;
  final FlutterSecureStorage secureStorage;

  @override
  Future<bool> isFirstLaunch() async {
    final prefs = await sharedPrefs;
    return !(prefs.getBool(SharedPreferencesConsts.firstLaunchKey) ?? false);
  }

  @override
  Future<void> markFirstLaunchCompleted() async {
    final prefs = await sharedPrefs;
    await prefs.setBool(SharedPreferencesConsts.firstLaunchKey, true);
  }

  @override
  Future<String> getOrCreateDeviceId() async {
    final existing = await secureStorage.read(
      key: SharedPreferencesConsts.deviceIdKey,
    );

    if (existing != null && existing.isNotEmpty) return existing;

    final newId = const Uuid().v4();

    await secureStorage.write(
      key: SharedPreferencesConsts.deviceIdKey,
      value: newId,
    );

    return newId;
  }
}
