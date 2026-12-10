import Cocoa
import FlutterMacOS
import Photos

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    installPhotosChannel(on: flutterViewController)

    super.awakeFromNib()
  }

  private func installPhotosChannel(on controller: FlutterViewController) {
    let channel = FlutterMethodChannel(
      name: "scrap_drawer/photos",
      binaryMessenger: controller.engine.binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "requestReadWrite" else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.requestPhotosReadWrite(result: result)
    }
  }

  private func requestPhotosReadWrite(result: @escaping FlutterResult) {
    if #available(macOS 11.0, *) {
      let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
      if status == .notDetermined {
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
          DispatchQueue.main.async {
            result(status == .authorized || status == .limited)
          }
        }
      } else {
        result(status == .authorized || status == .limited)
      }
    } else {
      let status = PHPhotoLibrary.authorizationStatus()
      if status == .notDetermined {
        PHPhotoLibrary.requestAuthorization { status in
          DispatchQueue.main.async { result(status == .authorized) }
        }
      } else {
        result(status == .authorized)
      }
    }
  }
}
