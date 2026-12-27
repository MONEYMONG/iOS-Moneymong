import AuthInterface
import BaseDomain

public struct AutoSignUseCase: AutoSignUseCaseInterface {
  private let userRepo: UserRepositoryInterface
  private let versionRepo: VersionRepositoryInterface
  private let notificationRepo: NotificationRepositoryInterface
  
  public init(
    userRepo: UserRepositoryInterface,
    versionRepo: VersionRepositoryInterface,
    notificationRepo: NotificationRepositoryInterface
  ) {
    self.userRepo = userRepo
    self.versionRepo = versionRepo
    self.notificationRepo = notificationRepo
  }
  
  public func execute() async throws {
    try await versionRepo.get()
    _ = try await userRepo.user()
    // 자동 로그인에 성공하면 푸시 토큰을 갱신한다. 실패해도 로그인은 유지한다.
    try? await notificationRepo.registerDeviceToken()
  }
}
