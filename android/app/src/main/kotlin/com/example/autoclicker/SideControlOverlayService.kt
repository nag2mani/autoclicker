package com.example.autoclicker

import android.app.*
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.Button
import android.widget.TextView
import android.graphics.Typeface
import androidx.core.app.NotificationCompat

class SideControlOverlayService : Service() {
    private var windowManager: WindowManager? = null
    private var controlView: View? = null
    private var isShowing = false
    private var initialY = 0
    private var initialTouchY = 0f
    private var controlY = 200
    private var isRunning = false
    private var onStartCallback: (() -> Unit)? = null
    private var onStopCallback: (() -> Unit)? = null
    private var onSettingsCallback: (() -> Unit)? = null

    companion object {
        private const val CHANNEL_ID = "side_control_overlay_channel"
        private const val NOTIFICATION_ID = 4
        
        fun startService(context: Context, y: Int = 200) {
            val intent = Intent(context, SideControlOverlayService::class.java).apply {
                putExtra("y", y)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }
        
        fun stopService(context: Context) {
            val intent = Intent(context, SideControlOverlayService::class.java)
            context.stopService(intent)
        }
        
        fun updateRunningState(context: Context, running: Boolean) {
            val intent = Intent(context, SideControlOverlayService::class.java).apply {
                action = "UPDATE_RUNNING"
                putExtra("running", running)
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
        when (intent?.action) {
            "UPDATE_RUNNING" -> {
                val running = intent.getBooleanExtra("running", false)
                updateRunningState(running)
                return START_STICKY
            }
        }
        
        val y = intent?.getIntExtra("y", 200) ?: 200
        controlY = y
        
        showControlPanel(y)
        
        val notification = createNotification()
        startForeground(NOTIFICATION_ID, notification)
        
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    override fun onDestroy() {
        super.onDestroy()
        hideControlPanel()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Side Control Overlay",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Shows side control panel overlay"
                setShowBadge(false)
            }
            
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Auto Clicker Control")
            .setContentText("Tap to return to app")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    private fun showControlPanel(y: Int) {
        if (isShowing) {
            updatePosition(y)
            return
        }
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !android.provider.Settings.canDrawOverlays(this)) {
            return
        }

        // Create vertical layout for buttons
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(android.graphics.Color.argb(240, 30, 30, 30))
            setPadding(8, 12, 8, 12)
        }

        // Play/Pause button with clear labels
        val playPauseButton = Button(this).apply {
            val buttonText = if (isRunning) "⏸ STOP" else "▶ START"
            text = buttonText
            textSize = 14f
            setTypeface(null, Typeface.BOLD)
            val bgColor = if (isRunning) 
                android.graphics.Color.argb(255, 244, 67, 54) // Red for stop
            else 
                android.graphics.Color.argb(255, 76, 175, 80) // Green for start
            setBackgroundColor(bgColor)
            setTextColor(android.graphics.Color.WHITE)
            setPadding(12, 16, 12, 16)
            setOnClickListener {
                val intent = Intent("com.example.autoclicker.ACTION_TOGGLE").apply {
                    putExtra("action", if (isRunning) "stop" else "start")
                    addFlags(Intent.FLAG_INCLUDE_STOPPED_PACKAGES)
                }
                sendBroadcast(intent)
            }
        }

        // Settings button with label
        val settingsButton = Button(this).apply {
            text = "⚙ SETTINGS"
            textSize = 12f
            setTypeface(null, Typeface.BOLD)
            setBackgroundColor(android.graphics.Color.argb(255, 96, 125, 139)) // Blue-grey
            setTextColor(android.graphics.Color.WHITE)
            setPadding(12, 16, 12, 16)
            setOnClickListener {
                val intent = Intent("com.example.autoclicker.ACTION_SETTINGS").apply {
                    addFlags(Intent.FLAG_INCLUDE_STOPPED_PACKAGES)
                }
                sendBroadcast(intent)
                // Also open the app
                val appIntent = Intent(this@SideControlOverlayService, MainActivity::class.java)
                appIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                startActivity(appIntent)
            }
        }

        layout.addView(playPauseButton, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT
        ).apply {
            setMargins(4, 4, 4, 8)
        })
        layout.addView(settingsButton, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT
        ).apply {
            setMargins(4, 4, 4, 4)
        })

        // Make layout draggable
        layout.setOnTouchListener { view, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    initialY = controlY
                    initialTouchY = event.rawY
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val deltaY = (event.rawY - initialTouchY).toInt()
                    controlY = initialY + deltaY
                    
                    val params = view.layoutParams as WindowManager.LayoutParams
                    params.y = controlY
                    windowManager?.updateViewLayout(view, params)
                    true
                }
                MotionEvent.ACTION_UP -> true
                else -> false
            }
        }

        this.controlView = layout

        val params = WindowManager.LayoutParams(
            140, // width - increased for better visibility
            WindowManager.LayoutParams.WRAP_CONTENT, // height
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                WindowManager.LayoutParams.TYPE_PHONE
            },
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        )

        params.gravity = Gravity.START or Gravity.TOP
        params.x = 0
        params.y = y

        try {
            windowManager?.addView(layout, params)
            isShowing = true
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun updatePosition(y: Int) {
        controlY = y
        controlView?.let { view ->
            val params = view.layoutParams as WindowManager.LayoutParams
            params.y = y
            windowManager?.updateViewLayout(view, params)
        }
    }

    private fun updateRunningState(running: Boolean) {
        isRunning = running
        // Update button text and color if view exists
        controlView?.let { view ->
            if (view is LinearLayout && view.childCount > 0) {
                val button = view.getChildAt(0) as? Button
                val buttonText = if (running) "⏸ STOP" else "▶ START"
                button?.text = buttonText
                val bgColor = if (running) 
                    android.graphics.Color.argb(255, 244, 67, 54) // Red for stop
                else 
                    android.graphics.Color.argb(255, 76, 175, 80) // Green for start
                button?.setBackgroundColor(bgColor)
            }
        }
    }

    private fun hideControlPanel() {
        if (controlView != null && isShowing) {
            try {
                windowManager?.removeView(controlView)
                isShowing = false
            } catch (e: Exception) {
                e.printStackTrace()
            }
            controlView = null
        }
    }

}
