import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';

/// Update types
enum UpdateType { flexible, immediate }

/// Update information from Firebase Remote Config
class UpdateInfo {
  final String? currentVersion;
  final String? latestVersion;
  final String? minimumRequiredVersion;
  final UpdateType updateType;
  final String? changelog;
  final String? updateUrl;
  final bool isUpdateAvailable;
  final bool isUpdateRequired;

  UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.minimumRequiredVersion,
    required this.updateType,
    required this.changelog,
    required this.updateUrl,
    required this.isUpdateAvailable,
    required this.isUpdateRequired,
  });
}

/// Service to handle in-app updates
class InAppUpdateService {
  static final InAppUpdateService _instance = InAppUpdateService._internal();
  static final FirebaseRemoteConfig _remoteConfig =
      FirebaseRemoteConfig.instance;

  factory InAppUpdateService() {
    return _instance;
  }

  InAppUpdateService._internal();

  /// Initialize Remote Config with default values
  static Future<void> initialize() async {
    try {
      // Set default values
      await _remoteConfig.setDefaults({
        'latest_app_version': '1.0.0',
        'minimum_required_version': '1.0.0',
        'update_type': 'flexible',
        'update_changelog': 'Bug fixes and improvements',
        'force_update_date': '2099-12-31',
        'android_update_url':
        'https://play.google.com/store/apps/details?id=com.voicemindai.app',
        'ios_update_url':
        'https://apps.apple.com/app/voicemind-ai/id1234567890',
      });

      // Fetch remote config (uses default cache settings)
      await _remoteConfig.ensureInitialized();

      // Fetch and activate in one call
      await _remoteConfig.fetchAndActivate();

      debugPrint('✅ InAppUpdateService initialized');
      debugPrint('📊 Remote Config parameters loaded');

      // Debug: Print all parameters
      _printRemoteConfigValues();
    } catch (e) {
      debugPrint('⚠️ InAppUpdateService init failed: $e');
      rethrow;
    }
  }

  /// Debug: Print all remote config values
  static void _printRemoteConfigValues() {
    try {
      debugPrint('''
      📋 Remote Config Values:
      • Latest Version: ${_remoteConfig.getString('latest_app_version')}
      • Minimum Version: ${_remoteConfig.getString('minimum_required_version')}
      • Update Type: ${_remoteConfig.getString('update_type')}
      • Changelog: ${_remoteConfig.getString('update_changelog')}
      • Android URL: ${_remoteConfig.getString('android_update_url')}
      • iOS URL: ${_remoteConfig.getString('ios_update_url')}
      ''');
    } catch (e) {
      debugPrint('Error printing config values: $e');
    }
  }

  /// Get current app version
  static Future<String> getCurrentVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e) {
      debugPrint('❌ Error getting version: $e');
      return '0.0.0';
    }
  }

  /// Check for updates
  static Future<UpdateInfo> checkForUpdates() async {
    try {
      // Try to fetch fresh config from Firebase
      try {
        await _remoteConfig.fetchAndActivate();
        debugPrint('🔄 Fresh config fetched from Firebase');
      } catch (e) {
        debugPrint('⚠️ Could not fetch fresh config, using cached: $e');
        // Use cached values if fetch fails
      }

      final currentVersion = await getCurrentVersion();
      final latestVersion =
      _remoteConfig.getString('latest_app_version');
      final minimumRequiredVersion =
      _remoteConfig.getString('minimum_required_version');
      final updateTypeString = _remoteConfig.getString('update_type');
      final changelog = _remoteConfig.getString('update_changelog');

      final updateType = updateTypeString == 'immediate'
          ? UpdateType.immediate
          : UpdateType.flexible;

      // Get platform-specific update URL
      final updateUrl = Platform.isAndroid
          ? _remoteConfig.getString('android_update_url')
          : _remoteConfig.getString('ios_update_url');

      final isUpdateAvailable =
      _isVersionGreater(latestVersion, currentVersion);
      final isUpdateRequired =
      _isVersionGreater(minimumRequiredVersion, currentVersion);

      debugPrint('''
      📊 Update Check:
      • Current: $currentVersion
      • Latest: $latestVersion
      • Minimum: $minimumRequiredVersion
      • Type: $updateType
      • Available: $isUpdateAvailable
      • Required: $isUpdateRequired
      ''');

      return UpdateInfo(
        currentVersion: currentVersion,
        latestVersion: latestVersion,
        minimumRequiredVersion: minimumRequiredVersion,
        updateType: updateType,
        changelog: changelog,
        updateUrl: updateUrl,
        isUpdateAvailable: isUpdateAvailable,
        isUpdateRequired: isUpdateRequired,
      );
    } catch (e) {
      debugPrint('❌ Error checking for updates: $e');
      return UpdateInfo(
        currentVersion: null,
        latestVersion: null,
        minimumRequiredVersion: null,
        updateType: UpdateType.flexible,
        changelog: null,
        updateUrl: null,
        isUpdateAvailable: false,
        isUpdateRequired: false,
      );
    }
  }

  /// Show update dialog (Flexible/Immediate)
  static Future<void> showUpdateDialog(
      BuildContext context,
      UpdateInfo info, {
        required Function() onUpdate,
        required Function() onLater,
      }) async {
    final isMandatory = info.isUpdateRequired;

    return showDialog(
      context: context,
      barrierDismissible: !isMandatory,
      builder: (context) {
        return Dialog(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Title
                Text(
                  isMandatory ? "Update Required" : "Update Available",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),

                /// Description (matches screenshot style)
                Text(
                  isMandatory
                      ? "You must update the app from "
                      "${info.currentVersion} to ${info.latestVersion} to continue."
                      : "You can now update this app from "
                      "${info.currentVersion} to ${info.latestVersion}",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade800,
                  ),
                ),

                const SizedBox(height: 26),

                /// Buttons - aligned Right + side by side
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!isMandatory)
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onLater();
                        },
                        child: Text("Maybe Later", style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade700,
                        ),),
                      ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onUpdate();
                      },
                      child: Text(
                        "Update",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }




  /// Launch app store
  static Future<void> launchUpdateUrl(String? updateUrl) async {
    if (updateUrl == null || updateUrl.isEmpty) {
      debugPrint('❌ Update URL is empty');
      return;
    }

    try {
      final Uri url = Uri.parse(updateUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(
          url,
          mode: LaunchMode.externalApplication,
        );
        debugPrint('✅ Launched update URL: $updateUrl');
      } else {
        debugPrint('❌ Cannot launch URL: $updateUrl');
      }
    } catch (e) {
      debugPrint('❌ Error launching update: $e');
    }
  }

  /// Compare versions (returns true if version1 > version2)
  static bool _isVersionGreater(String version1, String version2) {
    try {
      final v1 = version1.split('.');
      final v2 = version2.split('.');

      for (int i = 0; i < 3; i++) {
        final num v1Part = int.parse(v1[i]);
        final num v2Part = int.parse(v2[i]);

        if (v1Part > v2Part) return true;
        if (v1Part < v2Part) return false;
      }
      return false;
    } catch (e) {
      debugPrint('❌ Error comparing versions: $e');
      return false;
    }
  }

  /// Force update (app won't function until updated)
  static Future<void> forceUpdate(
      BuildContext context,
      UpdateInfo updateInfo,
      ) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            title: const Text(
              "Update Required",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "You must update the app from "
                      "${updateInfo.currentVersion ?? 'Unknown'} "
                      "to ${updateInfo.minimumRequiredVersion ?? 'Unknown'} "
                      "to continue using it.",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),

            /// Actions bottom-right aligned
            actionsAlignment: MainAxisAlignment.end,
            actions: [
              TextButton(
                onPressed: () {
                  launchUpdateUrl(updateInfo.updateUrl);
                },
                child: Text(
                  "Update",
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

}