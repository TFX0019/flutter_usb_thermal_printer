# Flutter USB Printer

Plugin de Flutter para imprimir en impresoras térmicas USB en Android. Compatible con comandos ESC/POS para recibos, facturas y tickets [https://github.com/DantSu/ESCPOS-ThermalPrinter-Android](https://github.com/DantSu/ESCPOS-ThermalPrinter-Android).

## 📋 Características

- ✅ Detección automática de impresoras USB conectadas
- ✅ Impresión de texto simple
- ✅ Impresión de comandos ESC/POS (recibos, facturas, códigos QR)
- ✅ Soporte para impresoras térmicas de 58mm y 80mm
- ✅ Compatible con `flutter_esc_pos_utils` para generación de contenido

## 🚀 Instalación

### 1. Agregar dependencia

Añade el plugin a tu `pubspec.yaml`:

```yaml
dependencies:
  flutter_usb_printer:
    git:
      url: https://github.com/tu-usuario/flutter_usb_printer.git
  flutter_esc_pos_utils: ^1.0.1 #opcional
```

### 2. Configurar Android

En tu archivo `android/settings.gradle`, agrega el repositorio de JitPack:

```gradle
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        maven { url 'https://jitpack.io' }
    }
}
```

**O si usas el formato antiguo** en `android/build.gradle`:

```gradle
allprojects { 
    repositories {
        google()
        mavenCentral()
        maven { url "https://jitpack.io" }
    }
}
```

### 3. Permisos en AndroidManifest.xml

Agrega los permisos necesarios en `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-feature android:name="android.hardware.usb.host" />
    <uses-permission android:name="android.permission.USB_PERMISSION" />
    
    <application>
        <!-- Tu configuración -->
    </application>
</manifest>
```

## 📖 Uso

### Importar el plugin

```dart
import 'package:flutter_usb_printer/flutter_usb_printer.dart';
import 'package:flutter_esc_pos_utils/flutter_esc_pos_utils.dart';
import 'dart:typed_data';
```

### 1. Listar impresoras USB conectadas

```dart
Future<void> listPrinters() async {
  final devices = await FlutterUsbPrinter.listDevices();
  print('Impresoras encontradas: $devices');
  
  // Resultado ejemplo:
  // [
  //   {
  //     "vendorId": 1234,
  //     "productId": 5678,
  //     "deviceName": "USB Thermal Printer"
  //   }
  // ]
}
```

### 2. Imprimir texto simple

```dart
Future<void> printSimpleText() async {
  final success = await FlutterUsbPrinter.printText(
    "[C]<b><font size='big'>MI TIENDA</font></b>\n"
    "[L]Producto A [R]\$10.00\n"
    "[L]Producto B [R]\$15.00\n"
    "[L]-----------------------------\n"
    "[R]<b>TOTAL: \$25.00</b>\n"
    "[C]¡Gracias por su compra!\n"
  );
  
  if (success) {
    print("✅ Impreso correctamente");
  } else {
    print("❌ Error al imprimir");
  }
}
```

#### Formato de texto:
- `[L]` - Alineación izquierda
- `[C]` - Alineación centrada
- `[R]` - Alineación derecha
- `<b>texto</b>` - Texto en negrita
- `<font size='big'>texto</font>` - Texto grande
- `<qrcode>contenido</qrcode>` - Código QR

### 3. Imprimir con ESC/POS (Facturas/Recibos)

```dart
Future<void> printInvoice() async {
  // 1. Cargar perfil de impresora
  final profile = await CapabilityProfile.load();
  final generator = Generator(PaperSize.mm58, profile); // mm58 o mm80
  
  // 2. Generar contenido ESC/POS
  List<int> bytes = [];
  
  // Encabezado
  bytes += generator.text(
    'FACTURA Nº 001',
    styles: PosStyles(
      align: PosAlign.center,
      bold: true,
      height: PosTextSize.size2,
    ),
  );
  
  bytes += generator.hr(); // Línea separadora
  
  // Detalles
  bytes += generator.text('Cliente: Juan Pérez');
  bytes += generator.text('Producto: Camisa deportiva');
  bytes += generator.text('Cantidad: 2');
  bytes += generator.text('Precio unitario: \$12.50');
  
  bytes += generator.hr();
  
  // Total
  bytes += generator.row([
    PosColumn(text: 'TOTAL:', width: 6, styles: PosStyles(bold: true)),
    PosColumn(
      text: '\$25.00',
      width: 6,
      styles: PosStyles(bold: true, align: PosAlign.right),
    ),
  ]);
  
  bytes += generator.feed(1);
  
  // Pie de página
  bytes += generator.text(
    '¡Gracias por su compra!',
    styles: PosStyles(align: PosAlign.center),
  );
  
  bytes += generator.cut(); // Cortar papel
  
  // 3. Convertir a Uint8List
  Uint8List data = Uint8List.fromList(bytes);
  
  // 4. Enviar a imprimir
  final success = await FlutterUsbPrinter.printBytes(data);
  
  if (success) {
    print("✅ Factura impresa");
  } else {
    print("❌ Error al imprimir");
  }
}
```

### 4. Imprimir código QR

```dart
Future<void> printQRCode() async {
  final profile = await CapabilityProfile.load();
  final generator = Generator(PaperSize.mm58, profile);
  
  List<int> bytes = [];
  
  bytes += generator.qrcode('https://mitienda.com/ticket/12345');
  bytes += generator.feed(2);
  bytes += generator.text(
    'Escanea para más info',
    styles: PosStyles(align: PosAlign.center),
  );
  bytes += generator.cut();
  
  await FlutterUsbPrinter.printBytes(Uint8List.fromList(bytes));
}
```

## 🎯 Ejemplo completo

```dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_esc_pos_utils/flutter_esc_pos_utils.dart';
import 'package:flutter_usb_printer/flutter_usb_printer.dart';

void main() => runApp(const MyApp());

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
                  debugPrint('🔌 Impresoras: $devices');
                },
                child: const Text("Listar impresoras USB"),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final success = await FlutterUsbPrinter.printText(
                    "[C]<b><font size='big'>RECIBO</font></b>\n"
                    "[L]Producto A [R]\$2.00\n"
                    "[L]Producto B [R]\$5.00\n"
                    "[L]-----------------------------\n"
                    "[R]<b>TOTAL: \$7.00</b>\n"
                    "[C]¡Gracias!\n"
                  );
                  debugPrint(success ? "✅ Impreso" : "❌ Error");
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
```

## 🔧 API Reference

### `listDevices()`
Retorna la lista de impresoras USB conectadas.

**Retorno:** `Future<List<Map<String, dynamic>>>`

```dart
[
  {
    "vendorId": 1234,
    "productId": 5678,
    "deviceName": "Thermal Printer"
  }
]
```

### `printText(String text)`
Imprime texto con formato simple.

**Parámetros:**
- `text`: String con el contenido a imprimir

**Retorno:** `Future<bool>` - `true` si se imprimió correctamente

### `printBytes(Uint8List data)`
Imprime datos en formato ESC/POS.

**Parámetros:**
- `data`: Bytes en formato ESC/POS

**Retorno:** `Future<bool>` - `true` si se imprimió correctamente

## ⚠️ Notas importantes

- El plugin requiere que la impresora USB esté físicamente conectada al dispositivo Android
- En algunos dispositivos, se solicitará permiso USB la primera vez
- Asegúrate de que la impresora sea compatible con comandos ESC/POS
- Para impresoras de 80mm, cambia `PaperSize.mm58` por `PaperSize.mm80`

## 🐛 Solución de problemas

**La impresora no se detecta:**
- Verifica que el cable USB esté conectado correctamente
- Confirma que los permisos USB estén configurados en AndroidManifest.xml
- Prueba reiniciar la aplicación después de conectar la impresora

**No imprime nada:**
- Verifica que la impresora tenga papel
- Confirma que la impresora esté encendida
- Revisa que los comandos ESC/POS sean compatibles con tu modelo

## 📄 Licencia

MIT License

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Por favor, abre un issue o pull request en el repositorio.