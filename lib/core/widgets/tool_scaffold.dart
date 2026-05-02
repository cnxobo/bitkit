import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ToolScaffold extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget>? actions;
  final Widget body;
  final VoidCallback? onClear;
  final VoidCallback? onPrimaryAction;

  const ToolScaffold({
    super.key,
    required this.title,
    required this.icon,
    this.actions,
    this.onClear,
    this.onPrimaryAction,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < AppBreakpoints.compact;

    final content = Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal(context),
                AppSpacing.pageTop(context),
                AppSpacing.pageHorizontal(context),
                compact ? AppSpacing.xl : AppSpacing.lg,
              ),
              child: Row(
                children: [
                  Icon(icon, size: 26, color: theme.colorScheme.onSurface),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (actions != null) ...[
                    const SizedBox(width: AppSpacing.lg),
                    ...actions!,
                  ],
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );

    final bindings = <ShortcutActivator, VoidCallback>{};
    if (onClear != null) {
      bindings[const SingleActivator(LogicalKeyboardKey.keyL, control: true)] =
          onClear!;
      bindings[const SingleActivator(LogicalKeyboardKey.keyL, meta: true)] =
          onClear!;
    }
    if (onPrimaryAction != null) {
      bindings[const SingleActivator(
        LogicalKeyboardKey.enter,
        control: true,
      )] = onPrimaryAction!;
      bindings[const SingleActivator(LogicalKeyboardKey.enter, meta: true)] =
          onPrimaryAction!;
    }

    if (bindings.isEmpty) return content;
    return CallbackShortcuts(bindings: bindings, child: content);
  }
}
