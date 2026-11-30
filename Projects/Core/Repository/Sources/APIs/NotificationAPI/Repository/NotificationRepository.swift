import Foundation

import BaseDomain
import MMNetworkInterface
import MMStorageInterface

public struct NotificationRepository: NotificationRepositoryInterface {
  private let networkManager: NetworkManagerInterfacae
  private let localStorage: LocalStorageInterface

  public init(
    networkManager: NetworkManagerInterfacae,
    localStorage: LocalStorageInterface
  ) {
    self.networkManager = networkManager
    self.localStorage = localStorage
  }

  /// Put: 디바이스 토큰 등록·갱신
  public func registerDeviceToken(_ token: String) async throws {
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
