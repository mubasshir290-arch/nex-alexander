package com.nex.alexander

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

/// Passes incoming-call events from the screening service to Flutter.
/// Events that arrive before Flutter is listening are held and sent later.
object CallBus {
    private val main = Handler(Looper.getMainLooper())
    private val pending = mutableListOf<Map<String, Any>>()
    private var sink: EventChannel.EventSink? = null

    @Synchronized
    fun post(number: String, time: Long) {
        val event = mapOf<String, Any>("number" to number, "time" to time)
        val s = sink
        if (s == null) {
            pending.add(event)
        } else {
            main.post { s.success(event) }
        }
    }

    @Synchronized
    fun attach(newSink: EventChannel.EventSink) {
        sink = newSink
        for (event in pending) {
            main.post { newSink.success(event) }
        }
        pending.clear()
    }

    @Synchronized
    fun detach() {
        sink = null
    }
}
