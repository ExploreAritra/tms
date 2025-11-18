package com.example.tms_app

import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val METHOD_CHANNEL = "ble_pairing/methods"
    private val EVENT_CHANNEL = "ble_pairing/events"
    private val BONDED_CHANNEL = "bonded_devices"

    private var eventSink: EventChannel.EventSink? = null

    // BroadcastReceiver to listen for pairing requests and bond state changes.
    private val bondingReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            val action = intent?.action ?: return
            val device: BluetoothDevice? = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
            val deviceId = device?.address

            when (action) {
                BluetoothDevice.ACTION_PAIRING_REQUEST -> {
                    val variant = intent.getIntExtra(BluetoothDevice.EXTRA_PAIRING_VARIANT, BluetoothDevice.ERROR)
                    val eventMap: Map<String, Any?> = mapOf(
                        "type" to "pairing_request",
                        "device" to deviceId,
                        "variant" to variant
                    )
                    eventSink?.success(eventMap)
                }
                BluetoothDevice.ACTION_BOND_STATE_CHANGED -> {
                    val state = intent.getIntExtra(BluetoothDevice.EXTRA_BOND_STATE, BluetoothDevice.ERROR)
                    val stateStr = when (state) {
                        BluetoothDevice.BOND_BONDING -> "bonding"
                        BluetoothDevice.BOND_BONDED -> "bonded"
                        BluetoothDevice.BOND_NONE -> "none"
                        else -> "none"
                    }
                    val eventMap: Map<String, Any?> = mapOf(
                        "type" to "bond_state",
                        "device" to deviceId,
                        "state" to stateStr
                    )
                    eventSink?.success(eventMap)
                }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Pairing methods channel (createBond / setPin)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "createBond" -> {
                    val deviceId: String? = call.argument("deviceId")
                    if (deviceId.isNullOrEmpty()) {
                        result.error("invalid_device", "deviceId is required", null)
                        return@setMethodCallHandler
                    }
                    val adapter: BluetoothAdapter? = BluetoothAdapter.getDefaultAdapter()
                    if (adapter == null) {
                        result.error("no_adapter", "Bluetooth adapter unavailable", null)
                        return@setMethodCallHandler
                    }
                    val device: BluetoothDevice = try {
                        adapter.getRemoteDevice(deviceId)
                    } catch (ex: IllegalArgumentException) {
                        result.error("invalid_mac", "Invalid deviceId", null)
                        return@setMethodCallHandler
                    }

                    try {
                        val method = device.javaClass.getMethod("createBond")
                        method.invoke(device)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("create_bond_failed", e.localizedMessage, null)
                    }
                }
                "setPin" -> {
                    val deviceId: String? = call.argument("deviceId")
                    val pin: String? = call.argument("pin")
                    if (deviceId.isNullOrEmpty() || pin.isNullOrEmpty()) {
                        result.error("invalid_args", "deviceId and pin are required", null)
                        return@setMethodCallHandler
                    }
                    val adapter: BluetoothAdapter? = BluetoothAdapter.getDefaultAdapter()
                    if (adapter == null) {
                        result.error("no_adapter", "Bluetooth adapter unavailable", null)
                        return@setMethodCallHandler
                    }
                    val device: BluetoothDevice = try {
                        adapter.getRemoteDevice(deviceId)
                    } catch (ex: IllegalArgumentException) {
                        result.error("invalid_mac", "Invalid deviceId", null)
                        return@setMethodCallHandler
                    }

                    try {
                        val bytes = pin.toByteArray(Charsets.UTF_8)
                        val method = device.javaClass.getMethod("setPin", ByteArray::class.java)
                        method.invoke(device, bytes)
                        val cancelMethod = device.javaClass.getMethod("cancelPairingUserInput")
                        cancelMethod.invoke(device)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("set_pin_failed", e.localizedMessage, null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Pairing events channel (bonding & pairing requests)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
                val filter = IntentFilter().apply {
                    addAction(BluetoothDevice.ACTION_PAIRING_REQUEST)
                    addAction(BluetoothDevice.ACTION_BOND_STATE_CHANGED)
                }
                registerReceiver(bondingReceiver, filter)
            }

            override fun onCancel(arguments: Any?) {
                unregisterReceiver(bondingReceiver)
                eventSink = null
            }
        })

        // Bonded devices channel (so Flutter can list paired devices even if not advertising)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BONDED_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getBondedDevices" -> {
                    try {
                        val adapter: BluetoothAdapter? = BluetoothAdapter.getDefaultAdapter()
                        if (adapter == null) {
                            result.success(emptyList<Map<String, Any?>>())
                            return@setMethodCallHandler
                        }

                        // Android 12+ requires BLUETOOTH_CONNECT permission to read bonded devices
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            val granted = ContextCompat.checkSelfPermission(
                                this@MainActivity,
                                Manifest.permission.BLUETOOTH_CONNECT
                            ) == PackageManager.PERMISSION_GRANTED
                            if (!granted) {
                                // Don’t crash; just return empty (Dart side treats missing gracefully)
                                result.success(emptyList<Map<String, Any?>>())
                                return@setMethodCallHandler
                            }
                        }

                        val bonded = adapter.bondedDevices ?: emptySet<BluetoothDevice>()
                        val list = bonded.map { dev ->
                            mapOf(
                                "id" to dev.address,
                                "name" to (dev.name ?: "")
                            )
                        }
                        result.success(list)
                    } catch (e: SecurityException) {
                        // If we hit permission issues at runtime, return empty list
                        result.success(emptyList<Map<String, Any?>>())
                    } catch (e: Exception) {
                        result.error("bonded_error", e.localizedMessage, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
