import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Theme mode + chat preferences, persisted as small JSON on device.
class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _enterToSend = true;
  bool _readReceipts = true;
  bool _notifications = true;
  String _myName = 'Md Rabbi Rayhan';
  String _myAbout = 'Flutter developer | Building Kotha BD';

  ThemeMode get themeMode => _themeMode;
  bool get enterToSend => _enterToSend;
  bool get readReceipts => _readReceipts;
  bool get notifications => _notifications;
  String get myName => _myName;
  String get myAbout => _myAbout;

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/kotha_bd_settings.json');
  }

  Future<void> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return;
      final json =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      _themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      );
      _enterToSend = json['enterToSend'] as bool? ?? true;
      _readReceipts = json['readReceipts'] as bool? ?? true;
      _notifications = json['notifications'] as bool? ?? true;
      _myName = json['myName'] as String? ?? _myName;
      _myAbout = json['myAbout'] as String? ?? _myAbout;
      notifyListeners();
    } catch (_) {
      // Keep defaults on any read problem.
    }
  }

  Future<void> _save() async {
    try {
      final file = await _file();
      await file.writeAsString(jsonEncode({
        'themeMode': _themeMode.name,
        'enterToSend': _enterToSend,
        'readReceipts': _readReceipts,
        'notifications': _notifications,
        'myName': _myName,
        'myAbout': _myAbout,
      }));
    } catch (_) {
      // Best-effort persistence.
    }
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    _save();
  }

  void setEnterToSend(bool v) {
    _enterToSend = v;
    notifyListeners();
    _save();
  }

  void setReadReceipts(bool v) {
    _readReceipts = v;
    notifyListeners();
    _save();
  }

  void setNotifications(bool v) {
    _notifications = v;
    notifyListeners();
    _save();
  }

  void updateProfile({required String name, required String about}) {
    _myName = name;
    _myAbout = about;
    notifyListeners();
    _save();
  }
}
