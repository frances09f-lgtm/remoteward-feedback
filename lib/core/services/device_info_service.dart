import 'package:device_info_plus/device_info_plus.dart';

/// Produces the "User Device" value that goes into the CSV export.
class DeviceInfoService {
  DeviceInfoService({DeviceInfoPlugin? plugin})
      : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;
  String? _cached;

  Future<String> describe() async {
    final String? cached = _cached;
    if (cached != null) return cached;
    String summary;
    try {
      final AndroidDeviceInfo info = await _plugin.androidInfo;
      final String model = '${info.manufacturer} ${info.model}'.trim();
      summary = '$model, Android ${info.version.release} '
          '(API ${info.version.sdkInt})';
    } catch (_) {
      summary = 'Unavailable';
    }
    _cached = summary;
    return summary;
  }
}
