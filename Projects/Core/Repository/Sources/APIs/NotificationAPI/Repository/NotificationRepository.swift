import Foundation

import BaseDomain
import MMNetworkInterface
import MMStorageInterface
import Utility

public struct NotificationRepository: NotificationRepositoryInterface {
  private let networkManager: NetworkManagerInterfacae
  private let localStorage: LocalStorageInterface
  private let fcmTokenProvider: () async throws -> String

  /// - Parameter fcmTokenProvider: 현재 FCM 토큰을 반환한다. 테스트에서 교체할 수 있도록 주입받는다.
  public init(
    networkManager: NetworkManagerInterfacae,
    localStorage: LocalStorageInterface,
    fcmTokenProvider: @escaping () async throws -> String = { try await PushNotificationManager.shared.fetchToken() }
  ) {
    self.networkManager = networkManager
    self.localStorage = localStorage
    self.fcmTokenProvider = fcmTokenProvider
  }

  /// Put: 디바이스 토큰 등록·갱신
  public func registerDeviceToken() async throws {
    let token = try await fcmTokenProvider()
    let targetType = NotificationAPI.registerDevice(
      .init(deviceId: localStorage.deviceID, token: token, platform: "IOS")
    )
    try await networkManager.request(target: targetType)
  }

  /// Delete: 디바이스 토큰 삭제
  public func deleteDeviceToken() async throws {
    let targetType = NotificationAPI.deleteDevice(deviceID: localStorage.deviceID)
    try await networkManager.request(target: targetType)
  }

  /// Post: 현재 기기로 테스트 알림 발송
  public func sendTestNotification(agencyID: Int?) async throws -> [NotificationDelivery] {
    let targetType = NotificationAPI.sendTest(
      .init(deviceId: localStorage.deviceID, agencyId: agencyID)
    )
    return try await networkManager.request(target: targetType, of: TestNotificationResponseDTO.self).toEntity
  }
}
