import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/core/utils/app_feedback.dart';
import 'package:bitkit/core/utils/clipboard_helper.dart';

class ActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;
  final String? shortcutLabel;

  const ActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.shortcutLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveTooltip =
        shortcutLabel == null ? tooltip : '$tooltip ($shortcutLabel)';
    return IconButton.outlined(
      icon: Icon(icon, size: 20),
      tooltip: effectiveTooltip,
      onPressed: onPressed,
      color: color ?? theme.colorScheme.onSurface,
      style: IconButton.styleFrom(
        fixedSize: const Size(
          AppControlSize.iconButton,
          AppControlSize.iconButton,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.mdRadius),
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
      shortcutLabel: 'Ctrl+C',
      onPressed:
          text.isEmpty
              ? () => AppFeedback.nothingToCopy(context)
              : () async {
                await copyToClipboard(text);
                if (context.mounted) {
                  AppFeedback.copied(context);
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
      shortcutLabel: 'Ctrl+V',
      onPressed: () async {
        final text = await pasteFromClipboard();
        if (text == null || text.isEmpty) {
          if (context.mounted) AppFeedback.nothingToPaste(context);
          return;
        }
        onPasted(text);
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
      shortcutLabel: 'Ctrl+L',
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
      onPressed:
          text.isEmpty
              ? () => AppFeedback.nothingToCopy(context)
              : () => shareText(text),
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
