package tech.lensor.resow

import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// The fingerprint question needs a FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "resow/screen")
            .setMethodCallHandler { call, result ->
                if (call.method != "hide") return@setMethodCallHandler result.notImplemented()
                val secure = WindowManager.LayoutParams.FLAG_SECURE
                if (call.arguments == true) window.addFlags(secure) else window.clearFlags(secure)
                result.success(null)
            }
    }
}
