import Foundation

/// 테스트 알림 발송 결과 (기기 1대 기준)
public struct NotificationDelivery: Equatable {
  public enum Status: String {
    case success = "SUCCESS"
    case failed = "FAILED"
    case skippedDisabled = "SKIPPED_DISABLED" // 알림 설정 OFF
    case noDevice = "NO_DEVICE" // 등록된 기기 없음
    case unknown
  }

  public let deviceID: String?
  public let platform: String?
  public let status: Status
  public let errorCode: String?

  public init(deviceID: String?, platform: String?, status: Status, errorCode: String?) {
    self.deviceID = deviceID
    self.platform = platform
    self.status = status
    self.errorCode = errorCode
  }
}
