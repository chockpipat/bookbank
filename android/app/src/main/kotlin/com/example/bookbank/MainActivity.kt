package com.example.bookbank

import android.content.pm.PackageManager
import com.example.bookbank.slip.SlipScanBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var slipScanBridge: SlipScanBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        slipScanBridge = SlipScanBridge(this, flutterEngine)
    }

    override fun onResume() {
        super.onResume()
        slipScanBridge?.startObserving()
    }

    override fun onPause() {
        slipScanBridge?.stopObserving()
        super.onPause()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (grantResults.isNotEmpty() &&
            grantResults.any { it == PackageManager.PERMISSION_GRANTED }
        ) {
            slipScanBridge?.onRequestPermissionsResult(requestCode, grantResults)
        } else {
            slipScanBridge?.onRequestPermissionsResult(requestCode, grantResults)
        }
    }
}
