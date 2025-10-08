import 'package:flutter/material.dart';
import 'package:flutter_usb_printer/flutter_usb_printer.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('USB Thermal Printer')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () async {
                  final devices = await FlutterUsbPrinter.listDevices();
                  debugPrint('🔌 Impresoras detectadas: $devices');
                },
                child: const Text("Listar impresoras USB"),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final success = await FlutterUsbPrinter.printText(
                    "[C]<b><font size='big'>RECIBO DESDE FLUTTER</font></b>\n" +
                    "[L]Producto A [R]\$2.00\n" +
                    "[L]Producto B [R]\$5.00\n" +
                    "[L]-----------------------------\n" +
                    "[R]<b>TOTAL: \$7.00</b>\n" +
                    "[C]<qrcode>https://miapp.com</qrcode>\n" +
                    "[C]¡Gracias por su compra!\n"
                  );
                  debugPrint(success ? "✅ Impreso correctamente" : "❌ Error al imprimir");
                },
                child: const Text("Imprimir recibo"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
