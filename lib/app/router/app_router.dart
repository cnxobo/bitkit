import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bitkit/app/home/home_page.dart';
import 'package:bitkit/app/router/app_shell.dart';
import 'package:bitkit/app/settings/settings_page.dart';
import 'package:bitkit/features/formatters/json_explorer/json_explorer_page.dart';
import 'package:bitkit/features/formatters/json_formatter/json_formatter_page.dart';
import 'package:bitkit/features/formatters/sql_formatter/sql_formatter_page.dart';
import 'package:bitkit/features/formatters/xml_formatter/xml_formatter_page.dart';
import 'package:bitkit/core/services/base64_codec_service.dart';
import 'package:bitkit/features/encoders/base64_encoder/base64_encoder_page.dart';
import 'package:bitkit/features/encoders/binary_base64/binary_base64_page.dart';
import 'package:bitkit/features/encoders/html_encoder/html_encoder_page.dart';
import 'package:bitkit/features/encoders/url_encoder/url_encoder_page.dart';
import 'package:bitkit/features/encoders/jwt_decoder/jwt_decoder_page.dart';
import 'package:bitkit/features/encoders/qr_code/qr_code_page.dart';
import 'package:bitkit/features/converters/number_base/number_base_page.dart';
import 'package:bitkit/features/converters/code_string_extractor/code_string_extractor_page.dart';
import 'package:bitkit/features/converters/code_string_builder/code_string_builder_page.dart';
import 'package:bitkit/features/converters/json_yaml/json_yaml_page.dart';
import 'package:bitkit/features/converters/date_time/date_time_page.dart';
import 'package:bitkit/features/generators/hash_generator/hash_generator_page.dart';
import 'package:bitkit/features/generators/lorem_ipsum/lorem_ipsum_page.dart';
import 'package:bitkit/features/generators/password_generator/password_generator_page.dart';
import 'package:bitkit/features/testers/regex_tester/regex_tester_page.dart';
import 'package:bitkit/features/testers/json_path_tester/json_path_tester_page.dart';
import 'package:bitkit/features/text/markdown_preview/markdown_preview_page.dart';
import 'package:bitkit/features/text/svg_preview/svg_preview_page.dart';
import 'package:bitkit/features/text/diff_viewer/diff_viewer_page.dart';
import 'package:bitkit/features/text/case_converter/case_converter_page.dart';
import 'package:bitkit/features/text/text_counter/text_counter_page.dart';
import 'package:bitkit/features/color/color_picker/color_picker_page.dart';
import 'package:bitkit/features/color/material_palette/material_palette_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder:
          (context, state, child) =>
              AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/', builder: (_, __) => const HomePage()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
        // Converters
        GoRoute(
          path: '/converters/code-extractor',
          builder:
              (_, state) => CodeStringExtractorPage(
                initialInput: state.uri.queryParameters['prefill'],
              ),
        ),
        GoRoute(
          path: '/converters/code-string-builder',
          builder:
              (_, state) => CodeStringBuilderPage(
                initialInput: state.uri.queryParameters['prefill'],
              ),
        ),
        GoRoute(
          path: '/converters/json-yaml',
          builder:
              (_, state) => JsonYamlPage(
                initialInput: state.uri.queryParameters['prefill'],
                initialYamlToJson:
                    state.uri.queryParameters['mode'] == 'yamlToJson',
              ),
        ),
        GoRoute(
          path: '/converters/date-time',
          builder:
              (_, state) => DateTimePage(
                initialInput: state.uri.queryParameters['prefill'],
              ),
        ),
        GoRoute(
          path: '/converters/number-base',
          builder: (_, __) => const NumberBasePage(),
        ),
        // Encoders
        GoRoute(
          path: '/encoders/html',
          builder: (_, __) => const HtmlEncoderPage(),
        ),
        GoRoute(
          path: '/encoders/url',
          builder:
              (_, state) => UrlEncoderPage(
                initialInput: state.uri.queryParameters['prefill'],
                initialDecode: state.uri.queryParameters['mode'] == 'decode',
              ),
        ),
        GoRoute(
          path: '/encoders/base64',
          builder:
              (_, state) => Base64EncoderPage(
                initialInput: state.uri.queryParameters['prefill'],
                initialDecode: state.uri.queryParameters['mode'] == 'decode',
                initialVariant:
                    state.uri.queryParameters['variant'] == 'urlSafe'
                        ? Base64Variant.urlSafe
                        : Base64Variant.standard,
                initialIncludePadding:
                    state.uri.queryParameters['padding'] != 'false',
              ),
        ),
        GoRoute(
          path: '/encoders/binary-base64',
          builder:
              (_, state) => BinaryBase64Page(
                initialInput: state.uri.queryParameters['prefill'],
                payloadId: state.uri.queryParameters['payloadId'],
              ),
        ),
        GoRoute(
          path: '/encoders/jwt',
          builder:
              (_, state) => JwtDecoderPage(
                initialInput: state.uri.queryParameters['prefill'],
                initialCreate: state.uri.queryParameters['mode'] == 'create',
              ),
        ),
        GoRoute(
          path: '/encoders/qr-code',
          builder: (_, __) => const QrCodePage(),
        ),
        // Formatters
        GoRoute(
          path: '/formatters/json',
          builder:
              (_, state) => JsonFormatterPage(
                initialInput: state.uri.queryParameters['prefill'],
                initialSortKeys:
                    state.uri.queryParameters['sortKeys'] == 'true',
              ),
        ),
        GoRoute(
          path: '/formatters/json-explorer',
          builder:
              (_, state) => JsonExplorerPage(
                initialInput: state.uri.queryParameters['prefill'],
              ),
        ),
        GoRoute(
          path: '/formatters/sql',
          builder:
              (_, state) => SqlFormatterPage(
                initialInput: state.uri.queryParameters['prefill'],
              ),
        ),
        GoRoute(
          path: '/formatters/xml',
          builder:
              (_, state) => XmlFormatterPage(
                initialInput: state.uri.queryParameters['prefill'],
                initialMinify: state.uri.queryParameters['mode'] == 'minify',
                initialIndent:
                    state.uri.queryParameters['indent'] == '4' ? 4 : 2,
              ),
        ),
        // Generators
        GoRoute(
          path: '/generators/hash',
          builder: (_, __) => const HashGeneratorPage(),
        ),
        GoRoute(
          path: '/generators/lorem-ipsum',
          builder: (_, __) => const LoremIpsumPage(),
        ),
        GoRoute(
          path: '/generators/password',
          builder: (_, __) => const PasswordGeneratorPage(),
        ),
        // Testers
        GoRoute(
          path: '/testers/regex',
          builder: (_, __) => const RegexTesterPage(),
        ),
        GoRoute(
          path: '/testers/json-path',
          builder: (_, __) => const JsonPathTesterPage(),
        ),
        // Text
        GoRoute(
          path: '/text/markdown-preview',
          builder:
              (_, state) => MarkdownPreviewPage(
                initialInput: state.uri.queryParameters['prefill'],
              ),
        ),
        GoRoute(
          path: '/text/svg-preview',
          builder:
              (_, state) => SvgPreviewPage(
                initialInput: state.uri.queryParameters['prefill'],
                payloadId: state.uri.queryParameters['payloadId'],
              ),
        ),
        GoRoute(path: '/text/diff', builder: (_, __) => const DiffViewerPage()),
        GoRoute(
          path: '/text/case-converter',
          builder: (_, __) => const CaseConverterPage(),
        ),
        GoRoute(
          path: '/text/counter',
          builder: (_, __) => const TextCounterPage(),
        ),
        // Color
        GoRoute(
          path: '/color/picker',
          builder:
              (_, state) => ColorPickerPage(
                initialInput: state.uri.queryParameters['prefill'],
              ),
        ),
        GoRoute(
          path: '/color/palette',
          builder: (_, __) => const MaterialPalettePage(),
        ),
      ],
    ),
  ],
);

String get currentRouteLocation {
  final uri = appRouter.routeInformationProvider.value.uri;
  final path = uri.path;
  return path.isEmpty ? '/' : path;
}
