package com.sistemmimarlari.dijital_muze

import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "ars_vision/native_assets"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "inspectAsset") {
                    val assetPath = call.argument<String>("assetPath")
                        ?: "assets/data/museum_manifest.json"
                    try {
                        val loader = FlutterInjector.instance().flutterLoader()
                        val key = loader.getLookupKeyForAsset(assetPath)
                        val fd = assets.openFd(key)
                        val length = fd.length
                        fd.close()
                        result.success(
                            mapOf(
                                "platform" to "Android (AssetManager)",
                                "lookupKey" to key,
                                "bytes" to length
                            )
                        )
                    } catch (e: Exception) {
                        result.error("ASSET_ERROR", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
