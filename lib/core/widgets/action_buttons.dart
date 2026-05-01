import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/utils/clipboard_helper.dart';

class ActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;

  const ActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconButton.outlined(
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      onPressed: onPressed,
      color: color ?? theme.colorScheme.onSurface,
      style: IconButton.styleFrom(
        fixedSize: const Size(42, 42),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
        backgroundColor: theme.colorScheme.surfaceContainerLow,
      ),
    );
  }
}

class CopyButton extends StatelessWidget {
  final String text;
  const CopyButton({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ActionButton(
      icon: Icons.copy,
      tooltip: l10n.actionCopy,
      onPressed:
          text.isEmpty
              ? () {}
              : () async {
                await copyToClipboard(text);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.copiedToClipboard),
                      duration: Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
    );
  }
}

class PasteButton extends StatelessWidget {
  final ValueChanged<String> onPasted;
  const PasteButton({super.key, required this.onPasted});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ActionButton(
      icon: Icons.paste,
      tooltip: l10n.actionPaste,
      onPressed: () async {
        final text = await pasteFromClipboard();
        if (text != null) onPasted(text);
      },
    );
  }
}

class ClearButton extends StatelessWidget {
  final VoidCallback onCleared;
  const ClearButton({super.key, required this.onCleared});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ActionButton(
      icon: Icons.clear,
      tooltip: l10n.actionClear,
      onPressed: onCleared,
    );
  }
}

class ShareButton extends StatelessWidget {
  final String text;
  const ShareButton({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ActionButton(
      icon: Icons.share,
      tooltip: l10n.actionShare,
      onPressed: text.isEmpty ? () {} : () => shareText(text),
    );
  }
}

class SwapButton extends StatelessWidget {
  final VoidCallback onSwap;
  const SwapButton({super.key, required this.onSwap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ActionButton(
      icon: Icons.swap_vert,
      tooltip: l10n.actionSwap,
      onPressed: onSwap,
    );
  }
}
