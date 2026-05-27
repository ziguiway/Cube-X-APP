class WifiAp {
  const WifiAp({required this.ssid, required this.rssi});
  final String ssid;
  final int rssi;
}

List<WifiAp> parseWifiScanData(String payload) {
  if (payload.isEmpty) {
    return [];
  }
  final list = <WifiAp>[];
  for (final part in payload.split('|')) {
    final comma = part.lastIndexOf(',');
    if (comma <= 0) continue;
    final ssid = part.substring(0, comma);
    final rssi = int.tryParse(part.substring(comma + 1)) ?? -100;
    if (ssid.isNotEmpty) {
      list.add(WifiAp(ssid: ssid, rssi: rssi));
    }
  }
  return list;
}
