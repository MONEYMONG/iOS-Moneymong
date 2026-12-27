public protocol FetchNotificationSettingUseCaseInterface {
  /// 푸시 알림 수신 여부를 조회한다.
  func execute() async throws -> Bool
}
