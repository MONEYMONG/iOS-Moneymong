import Foundation

import MMNetworkInterface
import Utility

enum NotificationAPI {
  case registerDevice(RegisterDeviceTokenRequestDTO) // 디바이스 토큰 등록·갱신
  case deleteDevice(deviceID: String) // 디바이스 토큰 삭제
  case sendTest(SendTestNotificationRequestDTO) // 테스트 알림 발송
}

extension NotificationAPI: TargetType {
  var baseURL: URL? {
    return try? Config.base.asURL()
  }

  var path: String {
    switch self {
    case .registerDevice: return "v1/notifications/devices"
    case let .deleteDevice(deviceID): return "v1/notifications/devices/\(deviceID)"
    case .sendTest: return "v1/notifications/test"
    }
  }

  var method: HTTPMethod {
    switch self {
    case .registerDevice: return .put
    case .deleteDevice: return .delete
    case .sendTest: return .post
    }
  }

  var task: HTTPTask {
    switch self {
    case let .registerDevice(param): return .requestJSONEncodable(params: param)
    case .deleteDevice: return .plain
    case let .sendTest(param): return .requestJSONEncodable(params: param)
    }
  }

  var headers: [String : String]? {
    return [
      "Content-Type": "application/json;charset=UTF-8"
    ]
  }
}
