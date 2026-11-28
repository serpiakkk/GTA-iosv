import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let arguments = ProcessInfo.processInfo.arguments
        let nativeDebugLaunch = arguments.contains("--boot-engine")
            || arguments.contains("--touch-controls-preview")
            || arguments.contains("--open-settings")
            || arguments.contains("--preload-autostart")
            || arguments.contains("--show-log")

        if nativeDebugLaunch {
            let native = NativePortViewController()
            native.launchImmediately = arguments.contains("--boot-engine")
            window.rootViewController = native
        } else {
            window.rootViewController = VantaLauncherViewController()
        }

        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}