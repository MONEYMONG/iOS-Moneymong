import BaseDomain
import PushNotificationInterface

public struct FetchNotificationSettingUseCase: FetchNotificationSettingUseCaseInterface {
  private let userRepo: UserRepositoryInterface

  public init(userRepo: UserRepositoryInterface) {
    self.userRepo = userRepo
  }

  public func execute() async throws -> Bool {
    try await userRepo.fetchNotificationSetting()
  }
}
