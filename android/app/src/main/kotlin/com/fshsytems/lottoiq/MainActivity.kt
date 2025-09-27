package com.fshsytems.lottoiq
//class MainActivity : FlutterActivity()


import android.content.Context
import android.view.LayoutInflater
import android.view.View
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import com.fshsytems.lottoiq.R  // Make sure this import is correct and your resources exist

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory("listTile", NativeAdFactoryExample(this))
    }
}

class NativeAdFactoryExample(private val context: Context) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        return NativeAdViewWrapper(context)
    }
}

class NativeAdViewWrapper(context: Context) : PlatformView {
    private val adView: NativeAdView = LayoutInflater.from(context).inflate(R.layout.my_native_ad_layout, null) as NativeAdView

    init {
        // Map your native ad layout views here
        adView.headlineView = adView.findViewById(R.id.ad_headline)
        adView.bodyView = adView.findViewById(R.id.ad_body)
        adView.callToActionView = adView.findViewById(R.id.ad_call_to_action)
        adView.iconView = adView.findViewById(R.id.ad_icon)
    }

    override fun getView(): View {
        return adView
    }

    override fun dispose() {
        // Cleanup if needed
    }
}
