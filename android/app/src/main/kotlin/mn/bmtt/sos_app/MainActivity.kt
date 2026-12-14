package mn.bmtt.sos_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity: local_auth needs it for the fingerprint prompt.
class MainActivity : FlutterFragmentActivity() {
    private var sosPending = false
    private var sosChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // High importance: emergency pushes pop up on screen with sound instead of sitting quietly in the tray.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel("sos_alerts", "Яаралтай дохио", NotificationManager.IMPORTANCE_HIGH)
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
        takeSos(intent)
    }

    // The Quick Settings tile's SOS waits here until the student home takes it.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        sosChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "heybro/sos").also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(sosPending)
                    sosPending = false
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takeSos(intent)
    }

    private fun takeSos(intent: Intent?) {
        if (intent?.getBooleanExtra(EXTRA_SOS, false) != true) return
        intent.removeExtra(EXTRA_SOS) // a recreated activity must not send again
        sosPending = true
        sosChannel?.invokeMethod("trigger", null)
    }

    companion object {
        const val EXTRA_SOS = "sos"
    }
}
