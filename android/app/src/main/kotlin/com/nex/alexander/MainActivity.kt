package com.nex.alexander

import android.Manifest
import android.app.role.RoleManager
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioManager
import android.os.Build
import android.telecom.TelecomManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val roleRequestCode = 4201
    private val answerRequestCode = 4202
    private var pendingRoleResult: MethodChannel.Result? = null
    private var pendingAnswerResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "nex/calls").setMethodCallHandler { call, result ->
            when (call.method) {
                "isScreeningActive" -> result.success(isScreeningActive())
                "requestScreening" -> requestScreening(result)
                "hasAnswerPermission" -> result.success(hasAnswerPermission())
                "requestAnswerPermission" -> requestAnswerPermission(result)
                "answerCall" -> answerCall(result)
                "endCall" -> endCall(result)
                "setSpeaker" -> setSpeaker(call.argument<Boolean>("on") ?: false, result)
                "readCallLog" -> result.success(DebugLog.read(this))
                "clearCallLog" -> {
                    DebugLog.clear(this)
                    result.success(true)
                }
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
        DebugLog.write(this, "app started, screening role held: " + isScreeningActive())
    }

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

    private fun hasAnswerPermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.ANSWER_PHONE_CALLS) ==
            PackageManager.PERMISSION_GRANTED

    private fun requestAnswerPermission(result: MethodChannel.Result) {
        if (hasAnswerPermission()) {
            result.success(true)
            return
        }
        pendingAnswerResult?.success(false)
        pendingAnswerResult = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.ANSWER_PHONE_CALLS),
            answerRequestCode
        )
    }

    private fun answerCall(result: MethodChannel.Result) {
        if (!hasAnswerPermission() || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            result.success(false)
            return
        }
        val telecom = getSystemService(TelecomManager::class.java)
        try {
            @Suppress("MissingPermission")
            telecom.acceptRingingCall()
            result.success(true)
        } catch (e: SecurityException) {
            result.success(false)
        }
    }

    private fun endCall(result: MethodChannel.Result) {
        if (!hasAnswerPermission() || Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
            result.success(false)
            return
        }
        val telecom = getSystemService(TelecomManager::class.java)
        try {
            @Suppress("MissingPermission")
            result.success(telecom.endCall())
        } catch (e: SecurityException) {
            result.success(false)
        }
    }

    private fun setSpeaker(on: Boolean, result: MethodChannel.Result) {
        val audio = getSystemService(AudioManager::class.java)
        audio.mode = if (on) AudioManager.MODE_IN_CALL else AudioManager.MODE_NORMAL
        audio.isSpeakerphoneOn = on
        result.success(true)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == answerRequestCode) {
            pendingAnswerResult?.success(hasAnswerPermission())
            pendingAnswerResult = null
        }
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
