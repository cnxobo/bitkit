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
    final hasActions = actions != null && actions!.isNotEmpty;

    final content = Material(
      color: theme.palette.pageBackground,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal(context),
                compact ? AppSpacing.md : AppSpacing.pageTop(context),
                AppSpacing.pageHorizontal(context),
                compact ? AppSpacing.md : AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        icon,
                        size: compact ? 22 : 26,
                        color: theme.palette.textPrimary,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: (compact
                                  ? theme.textTheme.titleLarge
                                  : theme.textTheme.headlineMedium)
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (hasActions && !compact) ...[
                        const SizedBox(width: AppSpacing.lg),
                        ...actions!,
                      ],
                    ],
                  ),
                  if (hasActions && compact) ...[
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      key: const Key('tool_scaffold_compact_actions'),
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: actions!,
                      ),
                    ),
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
      bindings[const SingleActivator(LogicalKeyboardKey.enter, control: true)] =
          onPrimaryAction!;
      bindings[const SingleActivator(LogicalKeyboardKey.enter, meta: true)] =
          onPrimaryAction!;
    }

    if (bindings.isEmpty) return content;
    return CallbackShortcuts(bindings: bindings, child: content);
  }
}
