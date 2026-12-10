package com.nex.alexander

import android.content.Context
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

object DebugLog {
    private const val FILE = "call_debug.log"
    private const val MAX_BYTES = 20000

    fun write(ctx: Context, line: String) {
        try {
            val f = File(ctx.filesDir, FILE)
            val stamp = SimpleDateFormat("MMM d h:mm:ss a", Locale.US).format(Date())
            f.appendText("$stamp  $line\n")
            if (f.length() > MAX_BYTES) {
                f.writeText(f.readText().takeLast(MAX_BYTES / 2))
            }
        } catch (_: Exception) {
        }
    }

    fun read(ctx: Context): String = try {
        File(ctx.filesDir, FILE).takeIf { it.exists() }?.readText() ?: ""
    } catch (_: Exception) {
        ""
    }

    fun clear(ctx: Context) {
        try {
            File(ctx.filesDir, FILE).delete()
        } catch (_: Exception) {
        }
    }
}
