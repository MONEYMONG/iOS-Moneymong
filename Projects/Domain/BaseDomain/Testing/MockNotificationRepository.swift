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
    public var registerDeviceToken: String?
    public var sendTestNotification: Int?? = nil
  }

  public var callCount: CallCount = .init()
  public var returnValue: ReturnValue = .init()
  public var inputValue: InputValue = .init()

  public init() {}

  public func registerDeviceToken(_ token: String) async throws {
    callCount.registerDeviceToken += 1
    inputValue.registerDeviceToken = token
  }

  public func deleteDeviceToken() async throws {
    callCount.deleteDeviceToken += 1
  }

  public func sendTestNotification(agencyID: Int?) async throws -> [NotificationDelivery] {
    callCount.sendTestNotification += 1
    inputValue.sendTestNotification = agencyID
    return returnValue.sendTestNotification
  }
}
