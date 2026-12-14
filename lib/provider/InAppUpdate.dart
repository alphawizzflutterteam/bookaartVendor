import 'package:flutter/material.dart';

import 'InAppUpadteService.dart';

class InAppUpdateProvider extends ChangeNotifier {
  final InAppUpdateService _updateService = InAppUpdateService();
  bool _updateCheckInProgress = false;

  bool get updateCheckInProgress => _updateCheckInProgress;

  InAppUpdateProvider() {
    _initializeUpdateCheck();
  }

  // Initialize update check on app start (silent - no dialog shown)
  void _initializeUpdateCheck() {
    _checkForUpdatesSilent();
  }

  Future<void> _checkForUpdatesSilent() async {
    _updateCheckInProgress = true;
    notifyListeners();

    try {
      await _updateService.checkForUpdateSilent();
    } catch (e) {
      print('Error checking for updates: $e');
    } finally {
      _updateCheckInProgress = false;
      notifyListeners();
    }
  }

  // Public method to check for updates from UI with user dialog
  Future<void> checkForUpdatesManually(BuildContext context) async {
    _updateCheckInProgress = true;
    notifyListeners();

    try {
      await _updateService.performFlexibleUpdateWithDialog(context);
    } catch (e) {
      print('Error checking for updates: $e');
    } finally {
      _updateCheckInProgress = false;
      notifyListeners();
    }
  }
}
