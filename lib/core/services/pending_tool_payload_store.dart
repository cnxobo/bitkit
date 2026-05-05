import 'dart:math';
import 'dart:typed_data';

const pendingToolPayloadPrefillLimit = 16 * 1024;

class PendingToolPayloadStore {
  PendingToolPayloadStore._();

  static final PendingToolPayloadStore instance = PendingToolPayloadStore._();

  final _random = Random();
  final _payloads = <String, PendingToolPayload>{};

  String putText(String text) {
    final id = _nextId();
    _payloads[id] = PendingToolPayload.text(text);
    return id;
  }

  String putBytes(Uint8List bytes, {String? fileName}) {
    final id = _nextId();
    _payloads[id] = PendingToolPayload.bytes(bytes, fileName: fileName);
    return id;
  }

  PendingToolPayload? get(String id) => _payloads[id];

  PendingToolPayload? take(String id) => _payloads.remove(id);

  void clear() => _payloads.clear();

  String _nextId() {
    String id;
    do {
      id =
          List.generate(
            16,
            (_) => _random.nextInt(16).toRadixString(16),
          ).join();
    } while (_payloads.containsKey(id));
    return id;
  }
}

sealed class PendingToolPayload {
  const PendingToolPayload();

  const factory PendingToolPayload.text(String value) = PendingTextPayload;

  const factory PendingToolPayload.bytes(Uint8List value, {String? fileName}) =
      PendingBytesPayload;
}

class PendingTextPayload extends PendingToolPayload {
  final String value;

  const PendingTextPayload(this.value);
}

class PendingBytesPayload extends PendingToolPayload {
  final Uint8List value;
  final String? fileName;

  const PendingBytesPayload(this.value, {this.fileName});
}
