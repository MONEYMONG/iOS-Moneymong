import Foundation

import MMNetworkInterface

/// 알림 설정
struct NotificationSettingResponseDTO: Responsable {
  let pushEnabled: Bool?

  /// 푸시 수신 여부
  var toEntity: Bool {
    pushEnabled ?? false
  }
}
