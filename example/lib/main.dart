import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_esc_pos_utils/flutter_esc_pos_utils.dart';
import 'package:flutter_usb_printer/flutter_usb_printer.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<void> printInvoice() async {
  // 1️⃣ Cargar el perfil de la impresora (58mm o 80mm)
  final profile = await CapabilityProfile.load();
  final generator = Generator(PaperSize.mm58, profile);

  // 2️⃣ Generar el contenido ESC/POS
  List<int> bytes = [];

  bytes += generator.text(
    'Factura Nº 001',
    styles: PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2),
  );
  bytes += generator.hr();
  bytes += generator.text('Cliente: Juan Pérez');
  bytes += generator.text('Producto: Camisa deportiva');
  bytes += generator.text('Precio: \$25.00');
  bytes += generator.hr();
  bytes += generator.text('Gracias por su compra!',
      styles: PosStyles(align: PosAlign.center));
  bytes += generator.cut();

  // 3️⃣ Convertir a Uint8List
  Uint8List data = Uint8List.fromList(bytes);

  // 4️⃣ Enviar a imprimir con tu plugin
  await FlutterUsbPrinter.printBytes(data);
}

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
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: printInvoice,
                child: const Text("Imprimir factura"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
