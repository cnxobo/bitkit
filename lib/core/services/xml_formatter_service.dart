import 'package:xml/xml.dart';

class XmlFormatterService {
  const XmlFormatterService();

  String format(String input) {
    return XmlDocument.parse(input).toXmlString(pretty: true, indent: '  ');
  }

  String minify(String input) {
    return XmlDocument.parse(input).toXmlString(pretty: false);
  }
}
