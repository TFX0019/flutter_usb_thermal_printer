import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flutter_usb_printer_method_channel.dart';

abstract class FlutterUsbPrinterPlatform extends PlatformInterface {
  /// Constructs a FlutterUsbPrinterPlatform.
  FlutterUsbPrinterPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterUsbPrinterPlatform _instance = MethodChannelFlutterUsbPrinter();

  /// The default instance of [FlutterUsbPrinterPlatform] to use.
  ///
  /// Defaults to [MethodChannelFlutterUsbPrinter].
  static FlutterUsbPrinterPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlutterUsbPrinterPlatform] when
  /// they register themselves.
  static set instance(FlutterUsbPrinterPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
