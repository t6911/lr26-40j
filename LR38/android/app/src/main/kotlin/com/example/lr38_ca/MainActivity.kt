package com.example.lr38_ca

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.broadcast/channel"
    private var timeReceiver: TimeBroadcastReceiver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "registerReceiver" -> {
                    registerTimeReceiver()
                    result.success(null)
                }
                "unregisterReceiver" -> {
                    unregisterTimeReceiver()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun registerTimeReceiver() {
        timeReceiver = TimeBroadcastReceiver()
        registerReceiver(timeReceiver, IntentFilter("android.intent.action.TIME_TICK"))
    }

    private fun unregisterTimeReceiver() {
        timeReceiver?.let { unregisterReceiver(it) }
        timeReceiver = null
    }
}

class TimeBroadcastReceiver : BroadcastReceiver() {
    // Твои имя и фамилия (должны совпадать с Dart, но показываем из native для background)
    private val fullName = "Картун Ярослав"

    override fun onReceive(context: Context, intent: Intent) {
        Toast.makeText(context, "Ваше имя: $fullName", Toast.LENGTH_SHORT).show()
    }
}