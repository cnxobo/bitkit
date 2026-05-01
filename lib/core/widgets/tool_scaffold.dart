import 'package:flutter/material.dart';

class ToolScaffold extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget>? actions;
  final Widget body;

  const ToolScaffold({
    super.key,
    required this.title,
    required this.icon,
    this.actions,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < 720;

    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 16 : 70,
                compact ? 20 : 64,
                compact ? 16 : 70,
                22,
              ),
              child: Row(
                children: [
                  Icon(icon, size: 26, color: theme.colorScheme.onSurface),
                  const SizedBox(width: 12),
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
                    const SizedBox(width: 16),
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
  }
}
