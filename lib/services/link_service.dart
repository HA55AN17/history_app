import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// يفتح رابطًا خارج التطبيق، ويعرض رسالة واضحة إذا تعذّر ذلك.
Future<void> openLink(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint('Link error: $e');
  }
  if (!ok) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('تعذّر فتح الرابط. تحقق من الاتصال بالإنترنت.'),
      ),
    );
  }
}

/// رابط بحث في خرائط جوجل يعمل على كل المنصات.
Uri mapUri(String query) =>
    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query});
