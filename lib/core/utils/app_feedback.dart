import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';

class AppFeedback {
  static void success(BuildContext context, String message) {
    _show(context, message);
  }

  static void info(BuildContext context, String message) {
    _show(context, message);
  }

  static void error(BuildContext context, String message) {
    _show(context, message, isError: true);
  }

  static void copied(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    success(context, l10n.copiedToClipboard);
  }

  static void nothingToCopy(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    info(context, l10n.feedbackNothingToCopy);
  }

  static void nothingToPaste(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    info(context, l10n.feedbackNothingToPaste);
  }

  static void _show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final theme = Theme.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1400),
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              isError ? theme.palette.danger : theme.palette.accent,
          showCloseIcon: isError,
        ),
      );
  }
}
