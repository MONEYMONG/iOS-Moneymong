import AuthInterface
import BaseDomain

public struct DeleteUserUseCase: DeleteUserUseCaseInterface {
  private let userRepo: UserRepositoryInterface
  private let notificationRepo: NotificationRepositoryInterface
  
  public init(userRepo: UserRepositoryInterface, notificationRepo: NotificationRepositoryInterface) {
    self.userRepo = userRepo
    self.notificationRepo = notificationRepo
  }
  
  public func execute() async throws {
    // 탈퇴 후에는 인증이 끊기므로 먼저 삭제한다. 실패해도 탈퇴는 진행한다.
    try? await notificationRepo.deleteDeviceToken()
    try await userRepo.withdrawl()
  }
}
