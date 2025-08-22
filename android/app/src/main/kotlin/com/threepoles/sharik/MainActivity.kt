package com.threepoles.sharik

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.nfc.NfcAdapter

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nfc_channel")
                .setMethodCallHandler { call, result ->
                    if (call.method == "hasNfc") {
                        val adapter = NfcAdapter.getDefaultAdapter(this)
                        val hasNfc = adapter != null
                        val enabled = adapter?.isEnabled == true
                        // return both if you want: map or boolean (here returns enabled)
                        result.success(hasNfc && enabled)
                    } else {
                        result.notImplemented()
                    }
                }
    }
}
