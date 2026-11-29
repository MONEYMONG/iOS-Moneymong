import UIKit
import UserNotifications

import FirebaseMessaging

public final class PushNotificationManager: NSObject {
  public static let shared = PushNotificationManager()

  /// FCM 토큰이 새로 발급되거나 갱신될 때 호출된다. 메인 스레드에서 호출된다.
  public var onTokenRefresh: ((String) -> Void)?

  /// 마지막으로 전달받은 FCM 토큰
  public private(set) var fcmToken: String?

  private override init() {
    super.init()
  }

  /// `FirebaseManager.initSDK()` 이후에 호출해야 한다.
  public func configure() {
    Messaging.messaging().delegate = self
  }

  /// 알림 권한을 요청하고, 허용되면 APNs 등록까지 진행한다.
  @discardableResult
  public func requestAuthorization() async -> Bool {
    let center = UNUserNotificationCenter.current()
    let granted = (try? await center.requestAuthorization(options: [.alert, .badge, .sound])) ?? false
    if granted {
      await registerForRemoteNotifications()
    }
    return granted
  }

  public func authorizationStatus() async -> UNAuthorizationStatus {
    await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
  }

  /// 이미 권한이 허용된 상태라면 APNs 등록만 다시 진행한다. 앱 실행 시 호출한다.
  public func registerIfAuthorized() async {
    let status = await authorizationStatus()
    guard status == .authorized || status == .provisional else { return }
    await registerForRemoteNotifications()
  }

  /// `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)`에서 받은 APNs 토큰을 FCM에 전달한다.
  public func setAPNsToken(_ deviceToken: Data) {
    Messaging.messaging().apnsToken = deviceToken
  }

  /// 현재 FCM 토큰을 조회한다. APNs 토큰이 아직 설정되지 않았다면 실패한다.
  public func fetchToken() async throws -> String {
    let token = try await Messaging.messaging().token()
    fcmToken = token
    return token
  }

  @MainActor
  private func registerForRemoteNotifications() {
    UIApplication.shared.registerForRemoteNotifications()
  }
}

extension PushNotificationManager: MessagingDelegate {
  public func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
    guard let fcmToken, !fcmToken.isEmpty else { return }
    DispatchQueue.main.async { [weak self] in
      self?.fcmToken = fcmToken
      self?.onTokenRefresh?(fcmToken)
    }
  }
}
