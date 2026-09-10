package com.example.novelmas

import android.webkit.CookieManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts the Flutter app, plus one small bridge Flutter cannot cross on its own.
 *
 * `webview_flutter` can set cookies but not read them, and the cookies that
 * matter here — the site's session token and Cloudflare's `cf_clearance` —
 * are HttpOnly, so `document.cookie` cannot see them either. Android's own
 * [CookieManager] has no such restriction: `getCookie(url)` returns the full
 * request header the WebView would send, HttpOnly entries included. That one
 * call is the whole reason this class exists.
 */
class MainActivity : FlutterActivity() {
    private companion object {
        const val CHANNEL = "novelmas/cookies"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getCookieHeader" -> {
                    val url = call.argument<String>("url")
                    if (url.isNullOrEmpty()) {
                        result.error("bad_args", "url is required", null)
                    } else {
                        // Null when the store holds nothing for this URL, which
                        // is a legitimate answer rather than a failure.
                        result.success(CookieManager.getInstance().getCookie(url))
                    }
                }

                "flush" -> {
                    // The WebView writes cookies lazily. Without this a session
                    // established seconds ago can still be missing from disk.
                    CookieManager.getInstance().flush()
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
    }
}
