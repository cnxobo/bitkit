class NumberBaseConversionResult {
  final String decimal;
  final String hex;
  final String octal;
  final String binary;

  const NumberBaseConversionResult({
    required this.decimal,
    required this.hex,
    required this.octal,
    required this.binary,
  });
}

class NumberBaseConverter {
  const NumberBaseConverter();

  NumberBaseConversionResult fromDecimal(String input) => _fromRadix(input, 10);
  NumberBaseConversionResult fromHex(String input) => _fromRadix(input, 16);
  NumberBaseConversionResult fromOctal(String input) => _fromRadix(input, 8);
  NumberBaseConversionResult fromBinary(String input) => _fromRadix(input, 2);

  NumberBaseConversionResult _fromRadix(String input, int radix) {
    final value = input.trim();
    if (value.isEmpty) {
      throw const FormatException('Input is empty');
    }
    final number = int.tryParse(value, radix: radix);
    if (number == null) {
      throw FormatException('Invalid base $radix number');
    }
    return NumberBaseConversionResult(
      decimal: number.toString(),
      hex: number.toRadixString(16).toUpperCase(),
      octal: number.toRadixString(8),
      binary: number.toRadixString(2),
    );
  }
}
