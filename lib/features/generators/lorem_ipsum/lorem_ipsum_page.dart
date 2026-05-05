import 'dart:math';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class LoremIpsumPage extends StatefulWidget {
  const LoremIpsumPage({super.key});

  @override
  State<LoremIpsumPage> createState() => _LoremIpsumPageState();
}

class _LoremIpsumPageState extends State<LoremIpsumPage> {
  int _paragraphCount = 3;
  int _sentencesPerParagraph = 5;
  bool _startWithClassic = true;
  String _output = '';

  static const _classicFirstSentence =
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.';

  static const _words = [
    'lorem',
    'ipsum',
    'dolor',
    'sit',
    'amet',
    'consectetur',
    'adipiscing',
    'elit',
    'sed',
    'do',
    'eiusmod',
    'tempor',
    'incididunt',
    'ut',
    'labore',
    'et',
    'dolore',
    'magna',
    'aliqua',
    'enim',
    'ad',
    'minim',
    'veniam',
    'quis',
    'nostrud',
    'exercitation',
    'ullamco',
    'laboris',
    'nisi',
    'aliquip',
    'ex',
    'ea',
    'commodo',
    'consequat',
    'duis',
    'aute',
    'irure',
    'in',
    'reprehenderit',
    'voluptate',
    'velit',
    'esse',
    'cillum',
    'fugiat',
    'nulla',
    'pariatur',
    'excepteur',
    'sint',
    'occaecat',
    'cupidatat',
    'non',
    'proident',
    'sunt',
    'culpa',
    'qui',
    'officia',
    'deserunt',
    'mollit',
    'anim',
    'id',
    'est',
    'laborum',
    'perspiciatis',
    'unde',
    'omnis',
    'iste',
    'natus',
    'error',
    'voluptatem',
    'accusantium',
    'doloremque',
    'laudantium',
    'totam',
    'rem',
    'aperiam',
    'eaque',
    'ipsa',
    'quae',
    'ab',
    'illo',
    'inventore',
    'veritatis',
    'quasi',
    'architecto',
    'beatae',
    'vitae',
    'dicta',
    'explicabo',
    'nemo',
    'ipsam',
    'voluptas',
    'aspernatur',
    'aut',
    'odit',
    'fugit',
    'consequuntur',
    'magni',
    'dolores',
    'eos',
    'ratione',
    'sequi',
    'nesciunt',
    'neque',
    'porro',
    'quisquam',
  ];

  String _generateSentence(Random rng) {
    final wordCount = 8 + rng.nextInt(12); // 8-19 words per sentence
    final words = <String>[];
    for (var i = 0; i < wordCount; i++) {
      words.add(_words[rng.nextInt(_words.length)]);
    }
    // Capitalize first word
    if (words.isNotEmpty) {
      words[0] = words[0][0].toUpperCase() + words[0].substring(1);
    }
    return '${words.join(' ')}.';
  }

  String _generateParagraph(Random rng, {bool isFirst = false}) {
    final sentences = <String>[];
    final count = _sentencesPerParagraph;

    if (isFirst && _startWithClassic) {
      sentences.add(_classicFirstSentence);
      for (var i = 1; i < count; i++) {
        sentences.add(_generateSentence(rng));
      }
    } else {
      for (var i = 0; i < count; i++) {
        sentences.add(_generateSentence(rng));
      }
    }

    return sentences.join(' ');
  }

  void _generate() {
    final rng = Random();
    final paragraphs = <String>[];
    for (var i = 0; i < _paragraphCount; i++) {
      paragraphs.add(_generateParagraph(rng, isFirst: i == 0));
    }
    setState(() => _output = paragraphs.join('\n\n'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ToolScaffold(
      title: l10n.toolLoremIpsum,
      icon: Icons.text_fields,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FilledButton.icon(
            onPressed: _generate,
            icon: const Icon(Icons.auto_fix_high, size: 18),
            label: Text(l10n.actionGenerate),
          ),
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Options card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.labelOptions,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.palette.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Paragraph count
                    Row(
                      children: [
                        Text(l10n.labelParagraphCount),
                        const Spacer(),
                        Text(
                          '$_paragraphCount',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Slider(
                      value: _paragraphCount.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: '$_paragraphCount',
                      onChanged:
                          (v) => setState(() => _paragraphCount = v.round()),
                    ),
                    const SizedBox(height: 8),
                    // Sentences per paragraph
                    Row(
                      children: [
                        Text(l10n.labelSentencesPerParagraph),
                        const Spacer(),
                        Text(
                          '$_sentencesPerParagraph',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Slider(
                      value: _sentencesPerParagraph.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: '$_sentencesPerParagraph',
                      onChanged:
                          (v) => setState(
                            () => _sentencesPerParagraph = v.round(),
                          ),
                    ),
                    const SizedBox(height: 8),
                    // Classic start checkbox
                    CheckboxListTile(
                      value: _startWithClassic,
                      onChanged:
                          (v) => setState(() => _startWithClassic = v ?? true),
                      title: Text(l10n.messageStartWithClassicLorem),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Output
            OutputPanel(
              label: l10n.outputLabel,
              value: _output,
              toolbar: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CopyButton(text: _output),
                  ShareButton(text: _output),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
