import AuthInterface
import BaseDomain

public struct LogoutUseCase: LogoutUseCaseInterface {
  private let userRepo: UserRepositoryInterface
  private let notificationRepo: NotificationRepositoryInterface
  
  public init(userRepo: UserRepositoryInterface, notificationRepo: NotificationRepositoryInterface) {
    self.userRepo = userRepo
    self.notificationRepo = notificationRepo
  }
  
  public func execute() async throws {
    // 액세스 토큰이 유효할 때 삭제해야 하므로 로그아웃보다 먼저 호출한다. 실패해도 로그아웃은 진행한다.
    try? await notificationRepo.deleteDeviceToken()
    try await userRepo.logout()
  }
}
