public protocol UpdateNotificationSettingUseCaseInterface {
  /// 푸시 알림 수신 여부를 변경하고, 서버에 반영된 값을 반환한다.
  func execute(pushEnabled: Bool) async throws -> Bool
}
