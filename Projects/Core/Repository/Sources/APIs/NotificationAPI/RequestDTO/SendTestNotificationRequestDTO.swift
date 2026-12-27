import Foundation

struct SendTestNotificationRequestDTO: Encodable {
  let deviceId: String? // nil이면 내 모든 기기로 발송
  let agencyId: Int?
}
