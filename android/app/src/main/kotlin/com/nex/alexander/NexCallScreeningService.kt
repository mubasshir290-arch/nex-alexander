package com.nex.alexander

import android.telecom.Call
import android.telecom.CallScreeningService

/// Android calls this for every incoming call once Nex holds the
/// call-screening role. Nex only observes: the call always rings normally,
/// it is never blocked, silenced, rejected or answered here.
class NexCallScreeningService : CallScreeningService() {
    override fun onCreate() {
        super.onCreate()
        DebugLog.write(this, "screening service created")
    }

    override fun onScreenCall(callDetails: Call.Details) {
        DebugLog.write(this, "onScreenCall: " + (callDetails.handle?.schemeSpecificPart ?: "no number"))
        val number = callDetails.handle?.schemeSpecificPart ?: "Unknown"
        CallBus.post(number, System.currentTimeMillis())

        respondToCall(
            callDetails,
            CallResponse.Builder()
                .setDisallowCall(false)
                .setRejectCall(false)
                .setSilenceCall(false)
                .setSkipCallLog(false)
                .setSkipNotification(false)
                .build()
        )
    }
}
