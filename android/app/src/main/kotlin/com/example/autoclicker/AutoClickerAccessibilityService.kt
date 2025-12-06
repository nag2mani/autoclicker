package com.example.autoclicker

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.content.Intent
import android.graphics.Path
import android.os.Build
import android.util.Log
import android.view.accessibility.AccessibilityEvent

class AutoClickerAccessibilityService : AccessibilityService() {
    
    companion object {
        @Volatile
        var instance: AutoClickerAccessibilityService? = null
            private set
        
        const val ACTION_INTERRUPT = "com.example.autoclicker.ACTION_INTERRUPT"
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
    }

    override fun onDestroy() {
        super.onDestroy()
        instance = null
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        
        val packageName = event.packageName?.toString() ?: ""
        // Ignore events from our own app
        if (packageName.contains("autoclicker")) return
        
        // Detect keyboard input and other interruptions
        when (event.eventType) {
            AccessibilityEvent.TYPE_VIEW_TEXT_CHANGED,
            AccessibilityEvent.TYPE_VIEW_TEXT_SELECTION_CHANGED,
            AccessibilityEvent.TYPE_VIEW_TEXT_TRAVERSED_AT_MOVEMENT_GRANULARITY -> {
                // Keyboard input detected - stop auto-clicker
                notifyInterruption("keyboard")
            }
            AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> {
                // Window change - user switched apps or opened something
                notifyInterruption("window_change")
            }
            AccessibilityEvent.TYPE_VIEW_CLICKED,
            AccessibilityEvent.TYPE_VIEW_LONG_CLICKED -> {
                // User manually clicked something - likely an interruption
                notifyInterruption("user_click")
            }
            AccessibilityEvent.TYPE_VIEW_SCROLLED -> {
                // User is scrolling - likely an interruption
                notifyInterruption("user_scroll")
            }
        }
    }

    override fun onInterrupt() {
        // Service interrupted - notify Flutter
        notifyInterruption("service_interrupt")
    }
    
    private fun notifyInterruption(reason: String) {
        try {
            val intent = Intent(ACTION_INTERRUPT).apply {
                putExtra("reason", reason)
                addFlags(Intent.FLAG_INCLUDE_STOPPED_PACKAGES)
            }
            sendBroadcast(intent)
            Log.d("AutoClicker", "Interruption detected: $reason")
        } catch (e: Exception) {
            Log.e("AutoClicker", "Error sending interruption broadcast: ${e.message}")
        }
    }

    fun performTap(x: Float, y: Float, durationMs: Int?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && instance != null) {
            try {
                val path = Path()
                // Create a tap by moving to the point and creating a very small movement
                // This ensures Android recognizes it as a gesture
                path.moveTo(x, y)
                path.lineTo(x + 1, y + 1) // Tiny movement to make it a valid gesture
                
                val duration = durationMs?.toLong() ?: 50L // Very short for tap
                
                val strokeDescription = GestureDescription.StrokeDescription(
                    path,
                    0,
                    duration
                )
                
                val gesture = GestureDescription.Builder()
                    .addStroke(strokeDescription)
                    .build()
                
                val dispatched = dispatchGesture(gesture, object : GestureResultCallback() {
                    override fun onCompleted(gestureDescription: GestureDescription?) {
                        super.onCompleted(gestureDescription)
                        Log.d("AutoClicker", "Tap completed at ($x, $y)")
                    }
                    
                    override fun onCancelled(gestureDescription: GestureDescription?) {
                        super.onCancelled(gestureDescription)
                        Log.w("AutoClicker", "Tap cancelled at ($x, $y)")
                    }
                }, null)
                
                if (!dispatched) {
                    Log.e("AutoClicker", "Failed to dispatch tap gesture at ($x, $y)")
                } else {
                    Log.d("AutoClicker", "Tap gesture dispatched at ($x, $y)")
                }
            } catch (e: Exception) {
                Log.e("AutoClicker", "Error performing tap: ${e.message}", e)
            }
        } else {
            Log.e("AutoClicker", "Cannot perform tap: SDK=${Build.VERSION.SDK_INT}, instance=${instance != null}")
        }
    }

    fun performSwipe(
        startX: Float,
        startY: Float,
        endX: Float,
        endY: Float,
        durationMs: Int?
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && instance != null) {
            try {
                val path = Path()
                path.moveTo(startX, startY)
                path.lineTo(endX, endY)
                
                val duration = durationMs?.toLong() ?: 400L
                val strokeDescription = GestureDescription.StrokeDescription(
                    path,
                    0,
                    duration
                )
                
                val gesture = GestureDescription.Builder()
                    .addStroke(strokeDescription)
                    .build()
                
                val dispatched = dispatchGesture(gesture, object : GestureResultCallback() {
                    override fun onCompleted(gestureDescription: GestureDescription?) {
                        super.onCompleted(gestureDescription)
                        Log.d("AutoClicker", "Swipe completed from ($startX, $startY) to ($endX, $endY)")
                    }
                    
                    override fun onCancelled(gestureDescription: GestureDescription?) {
                        super.onCancelled(gestureDescription)
                        Log.w("AutoClicker", "Swipe cancelled")
                    }
                }, null)
                
                if (!dispatched) {
                    Log.e("AutoClicker", "Failed to dispatch swipe gesture")
                }
            } catch (e: Exception) {
                Log.e("AutoClicker", "Error performing swipe: ${e.message}")
            }
        } else {
            Log.e("AutoClicker", "Cannot perform swipe: SDK=${Build.VERSION.SDK_INT}, instance=${instance != null}")
        }
    }
}
