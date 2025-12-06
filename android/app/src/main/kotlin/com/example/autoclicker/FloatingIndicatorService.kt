package com.example.autoclicker

import android.app.*
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import androidx.core.app.NotificationCompat

class FloatingIndicatorService : Service() {
    private var windowManager: WindowManager? = null
    private var floatingView: View? = null
    private var isShowing = false

    companion object {
        private const val CHANNEL_ID = "floating_indicator_channel"
        private const val NOTIFICATION_ID = 2
        
        fun startService(context: Context, mode: String) {
            val intent = Intent(context, FloatingIndicatorService::class.java).apply {
                putExtra("mode", mode)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }
        
        fun stopService(context: Context) {
            val intent = Intent(context, FloatingIndicatorService::class.java)
            context.stopService(intent)
        }
        
        fun updateMode(context: Context, mode: String) {
            val intent = Intent(context, FloatingIndicatorService::class.java).apply {
                action = "UPDATE_MODE"
                putExtra("mode", mode)
            }
            context.startService(intent)
        }
    }

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == "UPDATE_MODE") {
            val mode = intent.getStringExtra("mode") ?: "Running"
            updateFloatingView(mode)
            return START_STICKY
        }
        
        val mode = intent?.getStringExtra("mode") ?: "Running"
        showFloatingIndicator(mode)
        
        val notification = createNotification(mode)
        startForeground(NOTIFICATION_ID, notification)
        
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    override fun onDestroy() {
        super.onDestroy()
        hideFloatingIndicator()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Floating Indicator",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Shows floating indicator when auto clicker is running"
                setShowBadge(false)
            }
            
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(mode: String): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Auto Clicker: $mode")
            .setContentText("Tap to return to app")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    private fun showFloatingIndicator(mode: String) {
        if (isShowing) {
            updateFloatingView(mode)
            return
        }
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !android.provider.Settings.canDrawOverlays(this)) {
            return
        }

        // Create TextView programmatically
        val textView = TextView(this)
        textView.text = "▶ $mode"
        textView.setTextColor(android.graphics.Color.WHITE)
        textView.textSize = 14f
        textView.setPadding(30, 15, 30, 15)
        textView.setBackgroundColor(android.graphics.Color.argb(220, 76, 175, 80)) // Green with transparency
        
        floatingView = textView

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                WindowManager.LayoutParams.TYPE_PHONE
            },
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        )

        params.gravity = Gravity.TOP or Gravity.END
        params.x = 0
        params.y = 100

        try {
            windowManager?.addView(floatingView, params)
            isShowing = true
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun updateFloatingView(mode: String) {
        if (floatingView is TextView) {
            (floatingView as TextView).text = "▶ $mode"
        }
        
        // Update notification too
        val notification = createNotification(mode)
        val notificationManager = getSystemService(NotificationManager::class.java) as NotificationManager
        notificationManager.notify(NOTIFICATION_ID, notification)
    }

    private fun hideFloatingIndicator() {
        if (floatingView != null && isShowing) {
            try {
                windowManager?.removeView(floatingView)
                isShowing = false
            } catch (e: Exception) {
                e.printStackTrace()
            }
            floatingView = null
        }
    }
}
