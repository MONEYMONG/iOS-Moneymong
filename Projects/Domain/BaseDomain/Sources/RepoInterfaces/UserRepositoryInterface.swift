public protocol UserRepositoryInterface {
  func user() async throws -> UserInfo
  func fetchUserID() -> Int
  func fetchSelectedAgency() -> Int?
  func updateSelectedAgency(id: Int?)
  func logout() async throws
  func withdrawl() async throws
  /// 푸시 알림 수신 여부 조회
  func fetchNotificationSetting() async throws -> Bool
  /// 푸시 알림 수신 여부 변경. 변경된 값을 반환한다.
  func updateNotificationSetting(pushEnabled: Bool) async throws -> Bool
}
