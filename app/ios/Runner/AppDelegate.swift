import Flutter
import MLKitCommon
import MLKitTranslate
import Network
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let networkMonitor = NWPathMonitor()
  private var wifiReady = false
  private var modelChannel: FlutterMethodChannel?
  private let modelDownloader = WifiModelDownloader()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    networkMonitor.pathUpdateHandler = { [weak self] path in
      DispatchQueue.main.async {
        self?.wifiReady = path.status == .satisfied && path.usesInterfaceType(.wifi)
      }
    }
    networkMonitor.start(queue: DispatchQueue(label: "kr.skystate.network"))
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SkyStateModelNetwork") else {
      return
    }
    let channel = FlutterMethodChannel(
      name: "kr.skystate/model_network", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      switch call.method {
      case "wifiReady":
        result(self.wifiReady)
      case "downloadModel":
        guard self.wifiReady,
          let args = call.arguments as? [String: Any],
          let code = args["language"] as? String,
          ["ko", "zh"].contains(code)
        else {
          result(false)
          return
        }
        self.modelDownloader.download(code: code, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    modelChannel = channel
  }

  deinit {
    networkMonitor.cancel()
  }
}

// The pinned Flutter plugin permits cellular downloads on iOS. Keep its
// translation/check/delete APIs, but explicitly disable cellular here.
private final class WifiModelDownloader {
  private var pendingResult: FlutterResult?
  private var observers: [NSObjectProtocol] = []

  func download(code: String, result: @escaping FlutterResult) {
    guard pendingResult == nil else {
      result(false)
      return
    }
    let model = TranslateRemoteModel.translateRemoteModel(
      language: TranslateLanguage(rawValue: code))
    let manager = ModelManager.modelManager()
    if manager.isModelDownloaded(model) {
      result(true)
      return
    }
    pendingResult = result
    for (name, success) in [
      (Notification.Name.mlkitModelDownloadDidSucceed, true),
      (Notification.Name.mlkitModelDownloadDidFail, false),
    ] {
      observers.append(NotificationCenter.default.addObserver(
        forName: name, object: nil, queue: .main
      ) { [weak self] notification in
        guard let downloaded = notification.userInfo?[ModelDownloadUserInfoKey.remoteModel.rawValue]
          as? RemoteModel, downloaded == model else { return }
        self?.finish(success)
      })
    }
    let conditions = ModelDownloadConditions(
      allowsCellularAccess: false, allowsBackgroundDownloading: true)
    manager.download(model, conditions: conditions)
  }

  private func finish(_ success: Bool) {
    let result = pendingResult
    pendingResult = nil
    for observer in observers {
      NotificationCenter.default.removeObserver(observer)
    }
    observers.removeAll()
    result?(success)
  }

  deinit {
    for observer in observers {
      NotificationCenter.default.removeObserver(observer)
    }
  }
}
