import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> launchExternalUrl(
  BuildContext context, {
  required String url,
  String? fallbackMessage,
}) async {
  final uri = Uri.parse(url);
  final scaffoldMessenger = ScaffoldMessenger.of(context);

  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(
          fallbackMessage ??
              'Не удалось открыть ссылку. Попробуйте позже или позвоните вручную.',
        ),
      ),
    );
  }
}

