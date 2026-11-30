public protocol NotificationRepositoryInterface {
  /// 현재 기기의 FCM 토큰을 서버에 등록·갱신한다.
  func registerDeviceToken(_ token: String) async throws
  /// 현재 기기의 토큰을 서버에서 삭제한다. 로그아웃 API보다 먼저 호출해야 한다.
  func deleteDeviceToken() async throws
  /// 현재 기기로 테스트 알림을 보낸다. agencyID가 있으면 탭 시 해당 소속의 장부 화면으로 이동한다.
  func sendTestNotification(agencyID: Int?) async throws -> [NotificationDelivery]
}
