import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'flutter_usb_printer_platform_interface.dart';

/// An implementation of [FlutterUsbPrinterPlatform] that uses method channels.
class MethodChannelFlutterUsbPrinter extends FlutterUsbPrinterPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('flutter_usb_printer');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
