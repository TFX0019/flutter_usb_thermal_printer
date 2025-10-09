package com.eden.usbprinter.flutter_usb_printer

import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbManager
import androidx.annotation.NonNull
import com.dantsu.escposprinter.EscPosPrinter
import com.dantsu.escposprinter.connection.usb.UsbConnection
import com.dantsu.escposprinter.connection.usb.UsbPrintersConnections
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** FlutterUsbPrinterPlugin */
class FlutterUsbPrinterPlugin :
    FlutterPlugin,
    MethodCallHandler {
    // The MethodChannel that will the communication between Flutter and native Android
    //
    // This local reference serves to register the plugin with the Flutter Engine and unregister it
    // when the Flutter Engine is detached from the Activity
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "flutter_usb_printer")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(
        call: MethodCall,
        result: Result
    ) {
        when (call.method) {
            "printText" -> {
                val text = call.argument<String>("text") ?: ""
                val printed = printText(text)
                result.success(printed)
            }
            "listDevices" -> {
                val devices = listUsbDevices()
                result.success(devices)
            }
            "printBytes" -> {
                val bytes = call.argument<ByteArray>("bytes")
                if (bytes != null) {
                    printBytes(bytes)
                    result.success(true)
                } else {
                    result.error("NO_DATA", "No bytes received", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun printBytes(bytes: ByteArray): Boolean {
        return try {
            val usbManager = context.getSystemService(Context.USB_SERVICE) as UsbManager
            val usbConnection = UsbPrintersConnections.selectFirstConnected(context)

            if (usbConnection == null) {
                throw Exception("No se encontró ninguna impresora USB conectada")
            }

            val usbDevice: UsbDevice? = usbConnection.device
            if (!usbManager.hasPermission(usbDevice)) {
                val permissionIntent = PendingIntent.getBroadcast(
                    context, 0,
                    Intent("com.android.example.USB_PERMISSION"),
                    PendingIntent.FLAG_IMMUTABLE
                )
                usbManager.requestPermission(usbDevice, permissionIntent)
                throw Exception("Esperando permiso USB. Vuelve a intentar.")
            }

            val printer = EscPosPrinter(usbConnection, 203, 48f, 32)
            printer.printFormattedTextAndCut(String(bytes))
            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun printText(text: String): Boolean {
        return try {
            val usbManager = context.getSystemService(Context.USB_SERVICE) as UsbManager
            val usbConnection = UsbPrintersConnections.selectFirstConnected(context)

            if (usbConnection == null) {
                throw Exception("No se encontró ninguna impresora USB conectada")
            }

            val usbDevice: UsbDevice? = usbConnection.device
            if (!usbManager.hasPermission(usbDevice)) {
                val permissionIntent = PendingIntent.getBroadcast(
                    context, 0,
                    Intent("com.android.example.USB_PERMISSION"),
                    PendingIntent.FLAG_IMMUTABLE
                )
                usbManager.requestPermission(usbDevice, permissionIntent)
                throw Exception("Esperando permiso USB. Vuelve a intentar.")
            }

            val printer = EscPosPrinter(usbConnection, 203, 48f, 32)
            printer.printFormattedText(text)
            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun listUsbDevices(): List<Map<String, String>> {
        val usbManager = context.getSystemService(Context.USB_SERVICE) as UsbManager
        val devices = usbManager.deviceList.values
        val list = mutableListOf<Map<String, String>>()
        for (device in devices) {
            list.add(mapOf("name" to device.deviceName, "vendorId" to device.vendorId.toString()))
        }
        return list
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
