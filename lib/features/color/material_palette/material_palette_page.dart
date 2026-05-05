import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:flutter/services.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';

class MaterialPalettePage extends StatelessWidget {
  const MaterialPalettePage({super.key});

  static const _materialColors = <String, MaterialColor>{
    'Red': Colors.red,
    'Pink': Colors.pink,
    'Purple': Colors.purple,
    'Deep Purple': Colors.deepPurple,
    'Indigo': Colors.indigo,
    'Blue': Colors.blue,
    'Light Blue': Colors.lightBlue,
    'Cyan': Colors.cyan,
    'Teal': Colors.teal,
    'Green': Colors.green,
    'Light Green': Colors.lightGreen,
    'Lime': Colors.lime,
    'Yellow': Colors.yellow,
    'Amber': Colors.amber,
    'Orange': Colors.orange,
    'Deep Orange': Colors.deepOrange,
    'Brown': Colors.brown,
    'Grey': Colors.grey,
    'Blue Grey': Colors.blueGrey,
  };

  static const _shades = [100, 200, 300, 400, 500, 600, 700, 800, 900];

  String _toHex(Color color) {
    return '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).toUpperCase().padLeft(6, '0')}';
  }

  void _copyColor(BuildContext context, String hex) {
    final l10n = AppLocalizations.of(context)!;
    Clipboard.setData(ClipboardData(text: hex));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${l10n.copiedToClipboard}: $hex'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ToolScaffold(
      title: l10n.toolMaterialPalette,
      icon: Icons.color_lens,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children:
            _materialColors.entries.map((entry) {
              final name = entry.key;
              final swatch = entry.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.palette.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  GridView.count(
                    crossAxisCount: _shades.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 0.7,
                    children:
                        _shades.map((shade) {
                          final color = swatch[shade]!;
                          final hex = _toHex(color);
                          // Determine text color based on luminance
                          final isLight = color.computeLuminance() > 0.5;

                          return Tooltip(
                            message: '$name $shade\n$hex',
                            child: InkWell(
                              onTap: () => _copyColor(context, hex),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      shade.toString(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            isLight
                                                ? Colors.black87
                                                : Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      child: Text(
                                        hex,
                                        style: TextStyle(
                                          fontSize: 7,
                                          color:
                                              isLight
                                                  ? Colors.black54
                                                  : Colors.white70,
                                          fontFamily: 'monospace',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }).toList(),
      ),
    );
  }
}
