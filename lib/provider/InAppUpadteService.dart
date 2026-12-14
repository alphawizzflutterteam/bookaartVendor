import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

class InAppUpdateService {
  static final InAppUpdateService _instance = InAppUpdateService._internal();

  factory InAppUpdateService() {
    return _instance;
  }

  InAppUpdateService._internal();

  // Silent check for updates (no dialog shown)
  Future<void> checkForUpdateSilent() async {
    try {
      await InAppUpdate.checkForUpdate().then((updateInfo) {
        if (updateInfo.updateAvailability ==
            UpdateAvailability.updateAvailable) {
          if (updateInfo.immediateUpdateAllowed) {
            _performImmediateUpdate();
          } else if (updateInfo.flexibleUpdateAllowed) {
            _performFlexibleUpdate();
          }
        }
      }).catchError((e) {
        print('Update check error: $e');
      });
    } catch (e) {
      print('Error checking for update: $e');
    }
  }

  // Perform immediate update (forces user to update immediately)
  Future<void> _performImmediateUpdate() async {
    try {
      await InAppUpdate.performImmediateUpdate();
    } catch (e) {
      print('Error performing immediate update: $e');
    }
  }

  // Perform flexible update (user can defer the update)
  Future<void> _performFlexibleUpdate() async {
    try {
      await InAppUpdate.startFlexibleUpdate().then((_) {
        _completeFlexibleUpdate();
      }).catchError((e) {
        print('Error performing flexible update: $e');
      });
    } catch (e) {
      print('Error starting flexible update: $e');
    }
  }

  // Complete the flexible update
  Future<void> _completeFlexibleUpdate() async {
    try {
      await InAppUpdate.completeFlexibleUpdate().then((_) {
        print('Flexible update completed successfully');
      }).catchError((e) {
        print('Error completing flexible update: $e');
      });
    } catch (e) {
      print('Error completing flexible update: $e');
    }
  }

  // Flexible update with user confirmation dialog
  Future<void> performFlexibleUpdateWithDialog(BuildContext context) async {
    try {
      await InAppUpdate.checkForUpdate().then((updateInfo) {
        if (updateInfo.updateAvailability ==
            UpdateAvailability.updateAvailable) {
          if (updateInfo.immediateUpdateAllowed) {
            _showUpdateDialog(
              context,
              updateInfo,
              isFlexible: false,
            );
          } else if (updateInfo.flexibleUpdateAllowed) {
            _showUpdateDialog(
              context,
              updateInfo,
              isFlexible: true,
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Your app is already up to date!'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }).catchError((e) {
        print('Update check error: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error checking for updates: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      });
    } catch (e) {
      print('Error checking for update: $e');
    }
  }

  // Show update dialog
  void _showUpdateDialog(
    BuildContext context,
    AppUpdateInfo updateInfo, {
    bool isFlexible = false,
  }) {
    showDialog(
      context: context,
      barrierDismissible: isFlexible,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('📲 Update Available'),
          content: Text(
            isFlexible
                ? 'A new version of the app is available. Please update to enjoy the latest features and improvements.'
                : 'A critical update is required. Please update now to continue using the app.',
          ),
          actions: [
            if (isFlexible)
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Later'),
              ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                if (isFlexible) {
                  _performFlexibleUpdate();
                } else {
                  _performImmediateUpdate();
                }
              },
              child: const Text('Update Now'),
            ),
          ],
        );
      },
    );
  }
}
