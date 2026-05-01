import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

Future<void> copyToClipboard(String text) async {
  await Clipboard.setData(ClipboardData(text: text));
}

Future<String?> pasteFromClipboard() async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  return data?.text;
}

Future<void> shareText(String text, {String? subject}) async {
  await Share.share(text, subject: subject);
}
