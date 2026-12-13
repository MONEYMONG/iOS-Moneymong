import BaseDomain
import PushNotificationInterface

public struct UpdateNotificationSettingUseCase: UpdateNotificationSettingUseCaseInterface {
  private let userRepo: UserRepositoryInterface

  public init(userRepo: UserRepositoryInterface) {
    self.userRepo = userRepo
  }

  public func execute(pushEnabled: Bool) async throws -> Bool {
    try await userRepo.updateNotificationSetting(pushEnabled: pushEnabled)
  }
}
