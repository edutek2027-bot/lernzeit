import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shares texts through the platform's share sheet (on the web: the Web
/// Share API, otherwise an e-mail) and opens research links in the
/// browser. Tests replace it with a recording fake.
class ShareService {
  /// Opens the share sheet. Returns false if sharing is not possible here.
  Future<bool> shareText(String text, {String? subject, Rect? origin}) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, subject: subject, sharePositionOrigin: origin),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Opens an https link outside the app (browser). Other schemes are
  /// refused, so content can never start apps or calls.
  Future<bool> openLink(Uri uri) async {
    if (uri.scheme != 'https') return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
