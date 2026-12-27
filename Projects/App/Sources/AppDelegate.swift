import UIKit

import BaseDomain
import Utility

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    KakaoAuthManager.shared.initSDK()
    FirebaseManager.shared.initSDK()
    PushNotificationManager.shared.configure()
    Task {
      // 이미 알림 권한이 있으면 실행할 때마다 APNs 토큰을 다시 받는다 (토큰은 바뀔 수 있음).
      await PushNotificationManager.shared.registerIfAuthorized()
    }
    return true
  }

  // MARK: Remote Notification Registration
  func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    PushNotificationManager.shared.setAPNsToken(deviceToken)
  }

  func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    debugPrint("APNs 등록 실패: \(error.localizedDescription)")
  }
  
  // MARK: UISceneSession Lifecycle
  func application(
    _ application: UIApplication,
    configurationForConnecting connectingSceneSession: UISceneSession,
    options: UIScene.ConnectionOptions
  ) -> UISceneConfiguration {
    return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
  }
  
  func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {}
}
