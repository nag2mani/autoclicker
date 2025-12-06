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
import android.widget.ImageView
import androidx.core.app.NotificationCompat

class PointerOverlayService : Service() {
    private var windowManager: WindowManager? = null
    private var pointerView: View? = null
    private var isShowing = false
    private var initialX = 0
    private var initialY = 0
    private var initialTouchX = 0f
    private var initialTouchY = 0f
    private var pointerX = 0
    private var pointerY = 0
    private var pointerType = "tap" // "tap", "swipeUp", "swipeDown"
    
    companion object {
        private const val CHANNEL_ID = "pointer_overlay_channel"
        private const val NOTIFICATION_ID = 3
        
        @Volatile
        private var currentX: Int = 0
        @Volatile
        private var currentY: Int = 0
        
        fun getCurrentPosition(): Pair<Int, Int> {
            return Pair(currentX, currentY)
        }
        
        fun setCurrentPosition(x: Int, y: Int) {
            currentX = x
            currentY = y
        }
        
        fun startService(context: Context, x: Int, y: Int, type: String) {
            val intent = Intent(context, PointerOverlayService::class.java).apply {
                putExtra("x", x)
                putExtra("y", y)
                putExtra("type", type)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }
        
        fun stopService(context: Context) {
            val intent = Intent(context, PointerOverlayService::class.java)
            context.stopService(intent)
        }
        
        fun updatePosition(context: Context, x: Int, y: Int) {
            val intent = Intent(context, PointerOverlayService::class.java).apply {
                action = "UPDATE_POSITION"
                putExtra("x", x)
                putExtra("y", y)
            }
            context.startService(intent)
        }
        
        fun updateType(context: Context, type: String) {
            val intent = Intent(context, PointerOverlayService::class.java).apply {
                action = "UPDATE_TYPE"
                putExtra("type", type)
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
            "UPDATE_POSITION" -> {
                val x = intent.getIntExtra("x", pointerX)
                val y = intent.getIntExtra("y", pointerY)
                updatePointerPosition(x, y)
                return START_STICKY
            }
            "UPDATE_TYPE" -> {
                val type = intent.getStringExtra("type") ?: "tap"
                updatePointerType(type)
                return START_STICKY
            }
        }
        
        val x = intent?.getIntExtra("x", 0) ?: 0
        val y = intent?.getIntExtra("y", 0) ?: 0
        val type = intent?.getStringExtra("type") ?: "tap"
        
        pointerX = x
        pointerY = y
        pointerType = type
        PointerOverlayService.setCurrentPosition(x, y)
        
        showPointer(x, y, type)
        
        val notification = createNotification()
        startForeground(NOTIFICATION_ID, notification)
        
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    override fun onDestroy() {
        super.onDestroy()
        hidePointer()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Pointer Overlay",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Shows draggable pointer overlay"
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
            .setContentTitle("Auto Clicker Pointer")
            .setContentText("Tap to return to app")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    private fun showPointer(x: Int, y: Int, type: String) {
        if (isShowing) {
            updatePointerPosition(x, y)
            updatePointerType(type)
            return
        }
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !android.provider.Settings.canDrawOverlays(this)) {
            return
        }

        // Create a draggable circle view
        val capturedType = type
        val circleView = object : View(this@PointerOverlayService) {
            override fun onDraw(canvas: android.graphics.Canvas) {
                super.onDraw(canvas)
                val currentType = this@PointerOverlayService.pointerType
                val paint = android.graphics.Paint().apply {
                    color = when (currentType) {
                        "swipeUp" -> android.graphics.Color.argb(200, 156, 39, 176) // Purple
                        "swipeDown" -> android.graphics.Color.argb(200, 255, 152, 0) // Orange
                        else -> android.graphics.Color.argb(200, 33, 150, 243) // Blue
                    }
                    style = android.graphics.Paint.Style.FILL
                    isAntiAlias = true
                }
                val borderPaint = android.graphics.Paint().apply {
                    color = when (currentType) {
                        "swipeUp" -> android.graphics.Color.argb(255, 156, 39, 176)
                        "swipeDown" -> android.graphics.Color.argb(255, 255, 152, 0)
                        else -> android.graphics.Color.argb(255, 33, 150, 243)
                    }
                    style = android.graphics.Paint.Style.STROKE
                    strokeWidth = 6f
                    isAntiAlias = true
                }
                
                val centerX = width / 2f
                val centerY = height / 2f
                val radius = (width / 2f) - 3
                
                canvas.drawCircle(centerX, centerY, radius, paint)
                canvas.drawCircle(centerX, centerY, radius, borderPaint)
                
                // Draw icon/symbol in center
                val iconPaint = android.graphics.Paint().apply {
                    color = android.graphics.Color.WHITE
                    textSize = 24f
                    textAlign = android.graphics.Paint.Align.CENTER
                    isAntiAlias = true
                }
                
                val iconText = when (currentType) {
                    "swipeUp" -> "↑"
                    "swipeDown" -> "↓"
                    else -> "•"
                }
                
                val textY = centerY + (iconPaint.descent() + iconPaint.ascent()) / 2
                canvas.drawText(iconText, centerX, textY, iconPaint)
            }
        }.apply {
            setOnTouchListener { view, event ->
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        this@PointerOverlayService.initialX = this@PointerOverlayService.pointerX
                        this@PointerOverlayService.initialY = this@PointerOverlayService.pointerY
                        this@PointerOverlayService.initialTouchX = event.rawX
                        this@PointerOverlayService.initialTouchY = event.rawY
                        true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        val deltaX = (event.rawX - this@PointerOverlayService.initialTouchX).toInt()
                        val deltaY = (event.rawY - this@PointerOverlayService.initialTouchY).toInt()
                        this@PointerOverlayService.pointerX = this@PointerOverlayService.initialX + deltaX
                        this@PointerOverlayService.pointerY = this@PointerOverlayService.initialY + deltaY
                        
                        val params = view.layoutParams as WindowManager.LayoutParams
                        params.x = this@PointerOverlayService.pointerX - 25 // Center the pointer
                        params.y = this@PointerOverlayService.pointerY - 25
                        this@PointerOverlayService.windowManager?.updateViewLayout(view, params)
                        true
                    }
                    MotionEvent.ACTION_UP -> {
                        // Store current position
                        PointerOverlayService.setCurrentPosition(
                            this@PointerOverlayService.pointerX,
                            this@PointerOverlayService.pointerY
                        )
                        true
                    }
                    else -> false
                }
            }
        }
        
        // Set background color based on type
        val bgColor = when (type) {
            "swipeUp" -> android.graphics.Color.argb(200, 156, 39, 176) // Purple
            "swipeDown" -> android.graphics.Color.argb(200, 255, 152, 0) // Orange
            else -> android.graphics.Color.argb(200, 33, 150, 243) // Blue
        }
        circleView.setBackgroundColor(bgColor)
        
        // Make it circular
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            circleView.clipToOutline = true
        }

        this.pointerView = circleView

        val params = WindowManager.LayoutParams(
            50, // width
            50, // height
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                WindowManager.LayoutParams.TYPE_PHONE
            },
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        )

        params.gravity = Gravity.TOP or Gravity.START
        params.x = x - 25 // Center the pointer
        params.y = y - 25

        try {
            windowManager?.addView(circleView, params)
            isShowing = true
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun updatePointerPosition(x: Int, y: Int) {
        pointerX = x
        pointerY = y
        PointerOverlayService.setCurrentPosition(x, y)
        pointerView?.let { view ->
            val params = view.layoutParams as WindowManager.LayoutParams
            params.x = x - 25
            params.y = y - 25
            windowManager?.updateViewLayout(view, params)
        }
    }

    private fun updatePointerType(type: String) {
        pointerType = type
        pointerView?.let { view ->
            view.invalidate() // Force redraw with new type
        }
    }

    private fun hidePointer() {
        if (pointerView != null && isShowing) {
            try {
                windowManager?.removeView(pointerView)
                isShowing = false
            } catch (e: Exception) {
                e.printStackTrace()
            }
            pointerView = null
        }
    }

}
