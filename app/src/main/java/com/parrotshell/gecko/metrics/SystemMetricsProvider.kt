package com.parrotshell.gecko.metrics

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.TrafficStats
import android.os.BatteryManager
import android.os.Process

class SystemMetricsProvider(private val context: Context) {
    private val uid = Process.myUid()
    private var lastRx = TrafficStats.getUidRxBytes(uid).coerceAtLeast(0L)
    private var lastTx = TrafficStats.getUidTxBytes(uid).coerceAtLeast(0L)

    fun sampleNetSpeed(): Pair<String, String> {
        val rx = TrafficStats.getUidRxBytes(uid).coerceAtLeast(0L)
        val tx = TrafficStats.getUidTxBytes(uid).coerceAtLeast(0L)
        val dRx = (rx - lastRx).coerceAtLeast(0L)
        val dTx = (tx - lastTx).coerceAtLeast(0L)
        lastRx = rx; lastTx = tx
        return formatRate(dRx) to formatRate(dTx)
    }

    fun batteryPercent(): Int {
        val intent = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = intent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = intent?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
        return if (level >= 0 && scale > 0) (level * 100) / scale else -1
    }

    private fun formatRate(bytes: Long): String = when {
        bytes >= 1_048_576 -> "${bytes / 1_048_576}M"
        bytes >= 1024 -> "${bytes / 1024}K"
        else -> "${bytes}B"
    }
}
