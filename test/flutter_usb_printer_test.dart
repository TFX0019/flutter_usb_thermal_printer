// import 'package:flutter_test/flutter_test.dart';
// import 'package:flutter_usb_printer/flutter_usb_printer.dart';
// import 'package:flutter_usb_printer/flutter_usb_printer_platform_interface.dart';
// import 'package:flutter_usb_printer/flutter_usb_printer_method_channel.dart';
// import 'package:plugin_platform_interface/plugin_platform_interface.dart';

// class MockFlutterUsbPrinterPlatform
//     with MockPlatformInterfaceMixin
//     implements FlutterUsbPrinterPlatform {

//   @override
//   Future<String?> getPlatformVersion() => Future.value('42');
// }

// void main() {
//   final FlutterUsbPrinterPlatform initialPlatform = FlutterUsbPrinterPlatform.instance;

//   test('$MethodChannelFlutterUsbPrinter is the default instance', () {
//     expect(initialPlatform, isInstanceOf<MethodChannelFlutterUsbPrinter>());
//   });

//   test('getPlatformVersion', () async {
//     FlutterUsbPrinter flutterUsbPrinterPlugin = FlutterUsbPrinter();
//     MockFlutterUsbPrinterPlatform fakePlatform = MockFlutterUsbPrinterPlatform();
//     FlutterUsbPrinterPlatform.instance = fakePlatform;

//     expect(await flutterUsbPrinterPlugin.getPlatformVersion(), '42');
//   });
// }
