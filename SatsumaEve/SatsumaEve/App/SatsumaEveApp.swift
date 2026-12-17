import SwiftUI
import UIKit
import AppsFlyerLib

enum ZestPlate {
    static var number: String {
        ZestLoom.read("aknmnbhbjglkjcxzhxfd") ?? ""
    }
}

final class ZestWarden: NSObject, UIApplicationDelegate, AppsFlyerLibDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        ZestBell.open(launchOptions)
        let flyer = AppsFlyerLib.shared()
        flyer.appsFlyerDevKey = ZestSeal.mark
        flyer.appleAppID = ZestPlate.number
        flyer.waitForATTUserAuthorization(timeoutInterval: 60)
        flyer.delegate = self
        flyer.isDebug = false
        if application.applicationState == .active {
            flyer.start()
        }
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        AppsFlyerLib.shared().start()
    }

    func onConversionDataSuccess(_ conversionInfo: [AnyHashable: Any]) {}

    func onConversionDataFail(_ error: any Error) {}
}

@main
struct SatsumaEveApp: App {
    @UIApplicationDelegateAdaptor(ZestWarden.self) private var warden

    var body: some Scene {
        WindowGroup {
            LaunchView()
                .preferredColorScheme(.dark)
        }
    }
}
