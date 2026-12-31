import '../models/account_settings.dart';

abstract interface class SettingsRepository {
  AccountSettings? find(String userId);
  void save(String userId, AccountSettings settings);
}

class MemorySettingsRepository implements SettingsRepository {
  final _settings = <String, AccountSettings>{};

  @override
  AccountSettings? find(String userId) => _settings[userId];

  @override
  void save(String userId, AccountSettings settings) {
    _settings[userId] = settings;
  }
}
