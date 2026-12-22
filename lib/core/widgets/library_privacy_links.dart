import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _browser = MethodChannel('library/privacy_links');

Future<void> openLibraryPrivacy(
  BuildContext context, {
  bool deletion = false,
}) async {
  final path = deletion ? '/account-deletion' : '/privacy';
  try {
    if (await _browser.invokeMethod<bool>('open', path) == true) {
      return;
    }
  } on PlatformException {
    // Offer the URL even if this device has no browser available.
  } on MissingPluginException {
    // Desktop and web builds can still hand the public URL to the user.
  }
  if (!context.mounted) return;
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  final url = 'https://library.almanarsoft.com$path';
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(ar ? 'رابط المكتبة' : 'Library link'),
      content: SelectableText(url),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: url));
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(ar ? 'نسخ الرابط' : 'Copy link'),
        ),
      ],
    ),
  );
}
