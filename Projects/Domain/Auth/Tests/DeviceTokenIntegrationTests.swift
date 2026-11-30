import XCTest
@testable import Auth
@testable import BaseDomain
@testable import BaseDomainTesting

/// 로그인·자동 로그인·로그아웃·탈퇴 시 푸시 토큰 등록/삭제 동작 검증
final class DeviceTokenIntegrationTests: XCTestCase {
  private struct StubError: Error {}

  private final class StubVersionRepository: VersionRepositoryInterface {
    func get() async throws {}
  }

  var mockUserRepo: MockUserRepository!
  var mockNotificationRepo: MockNotificationRepository!

  override func setUpWithError() throws {
    mockUserRepo = MockUserRepository()
    mockNotificationRepo = MockNotificationRepository()
  }

  override func tearDownWithError() throws {
    mockUserRepo = nil
    mockNotificationRepo = nil
  }

  // MARK: - Logout

  func test_Logout_execute_호출_시_토큰을_삭제한_뒤_로그아웃한다() async throws {
    // Arrange
    let sut = LogoutUseCase(userRepo: mockUserRepo, notificationRepo: mockNotificationRepo)

    // Act
    try await sut.execute()

    // Assert
    XCTAssertEqual(mockNotificationRepo.callCount.deleteDeviceToken, 1)
    XCTAssertEqual(mockUserRepo.callCount.logout, 1)
  }

  func test_Logout_토큰_삭제가_실패해도_로그아웃은_진행된다() async throws {
    // Arrange
    mockNotificationRepo.error = StubError()
    let sut = LogoutUseCase(userRepo: mockUserRepo, notificationRepo: mockNotificationRepo)

    // Act
    try await sut.execute()

    // Assert
    XCTAssertEqual(mockUserRepo.callCount.logout, 1)
  }

  // MARK: - DeleteUser

  func test_DeleteUser_execute_호출_시_토큰을_삭제한_뒤_탈퇴한다() async throws {
    // Arrange
    mockNotificationRepo.error = StubError()
    let sut = DeleteUserUseCase(userRepo: mockUserRepo, notificationRepo: mockNotificationRepo)

    // Act
    try await sut.execute()

    // Assert
    XCTAssertEqual(mockNotificationRepo.callCount.deleteDeviceToken, 1)
    XCTAssertEqual(mockUserRepo.callCount.withdrawl, 1)
  }

  // MARK: - AutoSign

  func test_AutoSign_자동_로그인에_성공하면_토큰을_등록한다() async throws {
    // Arrange
    mockUserRepo.returnValue.user = UserInfo(id: 1, nickname: "", email: "", universityName: "", grade: 1, provider: "KAKAO")
    let sut = AutoSignUseCase(
      userRepo: mockUserRepo,
      versionRepo: StubVersionRepository(),
      notificationRepo: mockNotificationRepo
    )

    // Act
    try await sut.execute()

    // Assert
    XCTAssertEqual(mockNotificationRepo.callCount.registerDeviceToken, 1)
  }

  func test_AutoSign_토큰_등록이_실패해도_자동_로그인은_성공한다() async {
    // Arrange
    mockUserRepo.returnValue.user = UserInfo(id: 1, nickname: "", email: "", universityName: "", grade: 1, provider: "KAKAO")
    mockNotificationRepo.error = StubError()
    let sut = AutoSignUseCase(
      userRepo: mockUserRepo,
      versionRepo: StubVersionRepository(),
      notificationRepo: mockNotificationRepo
    )

    // Act & Assert
    do {
      try await sut.execute()
    } catch {
      XCTFail("토큰 등록 실패가 자동 로그인 실패로 이어지면 안 된다")
    }
  }
}
