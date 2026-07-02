import 'package:flutter/foundation.dart';

/// Holds the toggle state shown on the Settings screen (MVVM).
///
/// Everything is seeded with sensible defaults so the screen renders content
/// immediately, without any persistence layer.
class SettingsViewModel extends ChangeNotifier {
  bool darkMode = false;
  bool notifications = true;
  bool sounds = true;
  bool readReceipts = true;
  bool onlineStatus = true;
  bool wifiAutoDownload = true;

  void toggleDarkMode(bool value) {
    darkMode = value;
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    notifications = value;
    notifyListeners();
  }

  void toggleSounds(bool value) {
    sounds = value;
    notifyListeners();
  }

  void toggleReadReceipts(bool value) {
    readReceipts = value;
    notifyListeners();
  }

  void toggleOnlineStatus(bool value) {
    onlineStatus = value;
    notifyListeners();
  }

  void toggleWifiAutoDownload(bool value) {
    wifiAutoDownload = value;
    notifyListeners();
  }
}
