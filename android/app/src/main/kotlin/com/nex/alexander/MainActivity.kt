package com.nex.alexander

import android.app.role.RoleManager
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val roleRequestCode = 4201
    private var pendingRoleResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "nex/calls").setMethodCallHandler { call, result ->
            when (call.method) {
                "isScreeningActive" -> result.success(isScreeningActive())
                "requestScreening" -> requestScreening(result)
                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, "nex/calls/events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    CallBus.attach(events)
                }

                override fun onCancel(arguments: Any?) {
                    CallBus.detach()
                }
            }
        )
    }

    /// Call screening needs Android 10 (API 29) for the role.
    private fun isScreeningActive(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
        val roles = getSystemService(RoleManager::class.java)
        return roles.isRoleHeld(RoleManager.ROLE_CALL_SCREENING)
    }

    private fun requestScreening(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            result.success(false)
            return
        }
        val roles = getSystemService(RoleManager::class.java)
        if (roles.isRoleHeld(RoleManager.ROLE_CALL_SCREENING)) {
            result.success(true)
            return
        }
        pendingRoleResult?.success(false)
        pendingRoleResult = result
        @Suppress("DEPRECATION")
        startActivityForResult(
            roles.createRequestRoleIntent(RoleManager.ROLE_CALL_SCREENING),
            roleRequestCode
        )
    }

    @Suppress("DEPRECATION", "OVERRIDE_DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == roleRequestCode) {
            pendingRoleResult?.success(isScreeningActive())
            pendingRoleResult = null
        }
    }
}
