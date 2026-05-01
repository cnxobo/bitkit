import 'package:bitkit/core/services/number_base_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const converter = NumberBaseConverter();

  void expectValue(NumberBaseConversionResult result) {
    expect(result.decimal, '42');
    expect(result.hex, '2A');
    expect(result.octal, '52');
    expect(result.binary, '101010');
  }

  group('NumberBaseConverter', () {
    test(
      'converts from decimal',
      () => expectValue(converter.fromDecimal('42')),
    );

    test('converts from lowercase and uppercase hex', () {
      expectValue(converter.fromHex('2a'));
      expectValue(converter.fromHex('2A'));
    });

    test('converts from octal', () => expectValue(converter.fromOctal('52')));

    test(
      'converts from binary',
      () => expectValue(converter.fromBinary('101010')),
    );

    test('throws for invalid radix input and empty input', () {
      expect(() => converter.fromBinary('102'), throwsFormatException);
      expect(() => converter.fromDecimal(''), throwsFormatException);
    });
  });
}
