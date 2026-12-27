import PushNotificationInterface

public final class MockUpdateNotificationSettingUseCase: UpdateNotificationSettingUseCaseInterface {
  public var inputPushEnabled: Bool?

  public init() {}

  public func execute(pushEnabled: Bool) async throws -> Bool {
    inputPushEnabled = pushEnabled
    return pushEnabled
  }
}
