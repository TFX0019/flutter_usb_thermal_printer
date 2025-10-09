
import 'package:flutter/services.dart';

// import 'flutter_usb_printer_platform_interface.dart';

class FlutterUsbPrinter {
  static const MethodChannel _channel = MethodChannel('flutter_usb_printer');
  
  static Future<bool> printText(String text) async {
    final bool result = await _channel.invokeMethod('printText', {'text': text});
    return result;
  }

  static Future<List<Map<String, dynamic>>> listDevices() async {
    final List devices = await _channel.invokeMethod('listDevices');
    return devices.cast<Map<String, dynamic>>();
  }

  static Future<bool> printBytes(Uint8List data) async {
    final bool result = await _channel.invokeMethod('printBytes', {'bytes': data});
    return result;
  }

}