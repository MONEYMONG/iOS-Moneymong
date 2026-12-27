import XCTest
@testable import PushNotification
@testable import BaseDomain
@testable import BaseDomainTesting

final class PushNotificationUseCaseTests: XCTestCase {
  var mockUserRepo: MockUserRepository!

  override func setUpWithError() throws {
    mockUserRepo = MockUserRepository()
  }

  override func tearDownWithError() throws {
    mockUserRepo = nil
  }

  func test_FetchNotificationSetting_execute_호출_시_Repository의_설정값을_반환한다() async throws {
    // Arrange
    mockUserRepo.returnValue.fetchNotificationSetting = false
    let sut = FetchNotificationSettingUseCase(userRepo: mockUserRepo)

    // Act
    let output = try await sut.execute()

    // Assert
    XCTAssertFalse(output)
    XCTAssertEqual(mockUserRepo.callCount.fetchNotificationSetting, 1)
  }

  func test_UpdateNotificationSetting_execute_호출_시_전달한_값으로_변경하고_결과를_반환한다() async throws {
    // Arrange
    let sut = UpdateNotificationSettingUseCase(userRepo: mockUserRepo)

    // Act
    let output = try await sut.execute(pushEnabled: false)

    // Assert
    XCTAssertFalse(output)
    XCTAssertEqual(mockUserRepo.inputValue.updateNotificationSetting, false)
    XCTAssertEqual(mockUserRepo.callCount.updateNotificationSetting, 1)
  }
}
