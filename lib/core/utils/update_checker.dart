import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// In-app update prompt.
///
/// The latest published build is announced in Firestore
/// `platform_config/app_update`:
///   latestBuild: int    (CI run number, e.g. 5)
///   apkUrl: string      (download link for the new APK)
///   message: string     (optional, shown in the dialog)
///
/// After publishing a new APK, update that document and every
/// signed-in phone on an older build sees the prompt on next launch.
/// Best-effort: any failure is silent and never blocks the app.
class UpdateChecker {
  UpdateChecker._();

  static bool _checkedThisLaunch = false;

  static Future<void> checkAndPrompt(BuildContext context) async {
    if (_checkedThisLaunch || kIsWeb) return;
    _checkedThisLaunch = true;
    try {
      // platform_config is readable by signed-in users only.
      if (FirebaseAuth.instance.currentUser == null) return;
      final doc = await FirebaseFirestore.instance
          .collection('platform_config')
          .doc('app_update')
          .get();
      final data = doc.data();
      if (data == null) return;
      final latestBuild = (data['latestBuild'] as num?)?.toInt();
      final apkUrl = data['apkUrl'] as String?;
      if (latestBuild == null || apkUrl == null || apkUrl.isEmpty) return;

      final info = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(info.buildNumber) ?? 0;
      if (latestBuild <= currentBuild) return;
      if (!context.mounted) return;

      final amharic = Localizations.localeOf(context).languageCode == 'am';
      final message = (data['message'] as String?)?.trim();
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(amharic ? 'አዲስ ስሪት አለ' : 'Update available'),
          content: Text(
            (message != null && message.isNotEmpty)
                ? message
                : (amharic
                      ? 'የመተግበሪያው አዲስ ስሪት ወጥቷል። አሁን ያውርዱ።'
                      : 'A new version of the app is available. Download it now.'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(amharic ? 'በኋላ' : 'Later'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await launchUrl(
                  Uri.parse(apkUrl),
                  mode: LaunchMode.externalApplication,
                );
              },
              child: Text(amharic ? 'አዘምን' : 'Update now'),
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Update check skipped: $e');
    }
  }
}
