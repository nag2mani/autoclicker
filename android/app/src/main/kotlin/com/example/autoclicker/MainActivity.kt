package com.example.autoclicker

import android.accessibilityservice.AccessibilityServiceInfo
import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.accessibility.AccessibilityManager
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "autoclicker/accessibility"
    private val INTERRUPT_CHANNEL = "autoclicker/interrupt"
    private val CONTROL_CHANNEL = "autoclicker/control"
    private var interruptEventSink: EventChannel.EventSink? = null
    private var interruptReceiver: BroadcastReceiver? = null
    private var controlEventSink: EventChannel.EventSink? = null
    private var controlReceiver: BroadcastReceiver? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Set up EventChannel for interruptions
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, INTERRUPT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    interruptEventSink = events
                    setupInterruptReceiver()
                }

                override fun onCancel(arguments: Any?) {
                    interruptEventSink = null
                    removeInterruptReceiver()
                }
            }
        )
        
        // Set up EventChannel for side control actions
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, CONTROL_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    controlEventSink = events
                    setupControlReceiver()
                }

                override fun onCancel(arguments: Any?) {
                    controlEventSink = null
                    removeControlReceiver()
                }
            }
        )
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isAccessibilityEnabled" -> {
                    result.success(isAccessibilityServiceEnabled())
                }
                "requestAccessibilityPermission" -> {
                    requestAccessibilityPermission()
                    result.success(null)
                }
                "isOverlayPermissionGranted" -> {
                    result.success(Settings.canDrawOverlays(this))
                }
                "requestOverlayPermission" -> {
                    requestOverlayPermission()
                    result.success(null)
                }
                "performTap" -> {
                    val x = call.argument<Double>("x") ?: 0.0
                    val y = call.argument<Double>("y") ?: 0.0
                    val durationMs = call.argument<Int>("durationMs")
                    performTap(x, y, durationMs, result)
                }
                "performSwipe" -> {
                    val startX = call.argument<Double>("startX") ?: 0.0
                    val startY = call.argument<Double>("startY") ?: 0.0
                    val endX = call.argument<Double>("endX") ?: 0.0
                    val endY = call.argument<Double>("endY") ?: 0.0
                    val durationMs = call.argument<Int>("durationMs")
                    performSwipe(startX, startY, endX, endY, durationMs, result)
                }
                "startForegroundService" -> {
                    AutoClickerForegroundService.startService(this)
                    result.success(true)
                }
                "stopForegroundService" -> {
                    AutoClickerForegroundService.stopService(this)
                    result.success(true)
                }
                "showFloatingIndicator" -> {
                    val mode = call.argument<String>("mode") ?: "Running"
                    FloatingIndicatorService.startService(this, mode)
                    result.success(true)
                }
                "hideFloatingIndicator" -> {
                    FloatingIndicatorService.stopService(this)
                    result.success(true)
                }
                "updateFloatingIndicator" -> {
                    val mode = call.argument<String>("mode") ?: "Running"
                    FloatingIndicatorService.updateMode(this, mode)
                    result.success(true)
                }
                "showPointerOverlay" -> {
                    val x = call.argument<Int>("x") ?: 0
                    val y = call.argument<Int>("y") ?: 0
                    val type = call.argument<String>("type") ?: "tap"
                    PointerOverlayService.startService(this, x, y, type)
                    result.success(true)
                }
                "hidePointerOverlay" -> {
                    PointerOverlayService.stopService(this)
                    result.success(true)
                }
                "updatePointerPosition" -> {
                    val x = call.argument<Int>("x") ?: 0
                    val y = call.argument<Int>("y") ?: 0
                    PointerOverlayService.updatePosition(this, x, y)
                    result.success(true)
                }
                "updatePointerType" -> {
                    val type = call.argument<String>("type") ?: "tap"
                    PointerOverlayService.updateType(this, type)
                    result.success(true)
                }
                "showSideControlOverlay" -> {
                    val y = call.argument<Int>("y") ?: 200
                    SideControlOverlayService.startService(this, y)
                    result.success(true)
                }
                "hideSideControlOverlay" -> {
                    SideControlOverlayService.stopService(this)
                    result.success(true)
                }
                "updateSideControlRunning" -> {
                    val running = call.argument<Boolean>("running") ?: false
                    SideControlOverlayService.updateRunningState(this, running)
                    result.success(true)
                }
                "getPointerPosition" -> {
                    val position = PointerOverlayService.getCurrentPosition()
                    result.success(mapOf("x" to position.first, "y" to position.second))
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val am = getSystemService(Context.ACCESSIBILITY_SERVICE) as AccessibilityManager
        val enabledServices = am.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)
        
        for (service in enabledServices) {
            if (service.resolveInfo.serviceInfo.packageName == packageName) {
                return true
            }
        }
        return false
    }

    private fun requestAccessibilityPermission() {
        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
        startActivity(intent)
    }

    private fun requestOverlayPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            if (!Settings.canDrawOverlays(this)) {
                val intent = Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:$packageName")
                )
                startActivity(intent)
            }
        }
    }

    private fun performTap(x: Double, y: Double, durationMs: Int?, result: MethodChannel.Result) {
        val service = AutoClickerAccessibilityService.instance
        if (service != null) {
            service.performTap(x.toFloat(), y.toFloat(), durationMs)
            result.success(true)
        } else {
            result.success(false)
        }
    }

    private fun performSwipe(
        startX: Double,
        startY: Double,
        endX: Double,
        endY: Double,
        durationMs: Int?,
        result: MethodChannel.Result
    ) {
        val service = AutoClickerAccessibilityService.instance
        if (service != null) {
            service.performSwipe(
                startX.toFloat(),
                startY.toFloat(),
                endX.toFloat(),
                endY.toFloat(),
                durationMs
            )
            result.success(true)
        } else {
            result.success(false)
        }
    }
    
    private fun setupInterruptReceiver() {
        interruptReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action == AutoClickerAccessibilityService.ACTION_INTERRUPT) {
                    val reason = intent.getStringExtra("reason") ?: "unknown"
                    interruptEventSink?.success(mapOf("reason" to reason))
                }
            }
        }
        
        val filter = IntentFilter(AutoClickerAccessibilityService.ACTION_INTERRUPT)
        registerReceiver(interruptReceiver, filter)
    }
    
    private fun removeInterruptReceiver() {
        interruptReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (e: Exception) {
                // Receiver might not be registered
            }
        }
        interruptReceiver = null
    }
    
    private fun setupControlReceiver() {
        controlReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                when (intent?.action) {
                    "com.example.autoclicker.ACTION_TOGGLE" -> {
                        val action = intent.getStringExtra("action") ?: "start"
                        controlEventSink?.success(mapOf("action" to "toggle", "value" to action))
                    }
                    "com.example.autoclicker.ACTION_SETTINGS" -> {
                        controlEventSink?.success(mapOf("action" to "settings"))
                    }
                }
            }
        }
        
        val filter = IntentFilter().apply {
            addAction("com.example.autoclicker.ACTION_TOGGLE")
            addAction("com.example.autoclicker.ACTION_SETTINGS")
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(controlReceiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            registerReceiver(controlReceiver, filter)
        }
    }
    
    private fun removeControlReceiver() {
        controlReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (e: Exception) {
                // Receiver might not be registered
            }
        }
        controlReceiver = null
    }
    
    override fun onDestroy() {
        super.onDestroy()
        removeInterruptReceiver()
        removeControlReceiver()
    }
}
