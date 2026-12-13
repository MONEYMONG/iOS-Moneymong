import Foundation

import BaseDomain

public class MockNotificationRepository: NotificationRepositoryInterface {
  public struct CallCount {
    public var registerDeviceToken = 0
    public var deleteDeviceToken = 0
    public var sendTestNotification = 0
  }

  public struct ReturnValue {
    public var sendTestNotification: [NotificationDelivery] = []
  }

  public struct InputValue {
    public var sendTestNotification: Int?? = nil
  }

  public var callCount: CallCount = .init()
  public var returnValue: ReturnValue = .init()
  public var inputValue: InputValue = .init()
  /// 설정하면 모든 메서드가 이 에러를 던진다.
  public var error: Error?

  public init() {}

  public func registerDeviceToken() async throws {
    callCount.registerDeviceToken += 1
    if let error { throw error }
  }

  public func deleteDeviceToken() async throws {
    callCount.deleteDeviceToken += 1
    if let error { throw error }
  }

  public func sendTestNotification(agencyID: Int?) async throws -> [NotificationDelivery] {
    callCount.sendTestNotification += 1
    inputValue.sendTestNotification = agencyID
    if let error { throw error }
    return returnValue.sendTestNotification
  }
}
