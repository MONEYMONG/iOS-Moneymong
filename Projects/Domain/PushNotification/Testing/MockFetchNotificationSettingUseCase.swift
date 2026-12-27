import PushNotificationInterface

public final class MockFetchNotificationSettingUseCase: FetchNotificationSettingUseCaseInterface {
  public var returnValue = true

  public init() {}

  public func execute() async throws -> Bool {
    returnValue
  }
}
