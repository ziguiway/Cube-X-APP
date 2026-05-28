sealed class BleResponse {
  const BleResponse();
}

class BleOk extends BleResponse {
  const BleOk([this.detail]);
  final String? detail;
}

class BleFail extends BleResponse {
  const BleFail(this.reason);
  final String reason;
}

class BleData extends BleResponse {
  const BleData(this.payload);
  final String payload;
}

BleResponse parseBleResponse(String raw) {
  final trimmed = raw.trim();
  if (trimmed == 'OK') {
    return const BleOk();
  }
  if (trimmed.startsWith('OK:')) {
    return BleOk(trimmed.substring(3));
  }
  if (trimmed.startsWith('FAIL:')) {
    return BleFail(trimmed.substring(5));
  }
  if (trimmed.startsWith('DATA:')) {
    return BleData(trimmed.substring(5));
  }
  if (trimmed.isEmpty) {
    return const BleFail('empty response');
  }
  return BleFail('unknown response: $trimmed');
}
