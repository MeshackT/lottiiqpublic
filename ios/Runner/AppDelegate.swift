import UIKit
import Flutter
import GoogleMobileAds

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    let factory = NativeAdFactoryExample(messenger: self.registrar(forPlugin: "GoogleMobileAdsPlugin")!.messenger())
    self.registrar(forPlugin: "GoogleMobileAdsPlugin")?.register(factory, withId: "listTile")

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

// This is a minimal example of a native ad factory class,
// you must implement the necessary methods to create the native ad view
class NativeAdFactoryExample: NSObject, FlutterPlatformViewFactory {
  private var messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    // Return your native ad view here
    return NativeAdView(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}

class NativeAdView: NSObject, FlutterPlatformView {
  private var _view: UIView

  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    _view = UIView(frame: frame)
    super.init()
    // Setup your native ad view UI here and load ad assets
  }

  func view() -> UIView {
    return _view
  }
}
