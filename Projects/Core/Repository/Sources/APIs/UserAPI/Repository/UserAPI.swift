import Foundation

import MMNetworkInterface
import Utility

enum UserAPI {
  case user // 내정보 조회
  case logout(LogoutRequestDTO) // 로그아웃
  case withdrawl // 회원탈퇴
  case notificationSetting // 알림 설정 조회
  case updateNotificationSetting(UpdateNotificationSettingRequestDTO) // 알림 설정 변경
}

extension UserAPI: TargetType {
  var baseURL: URL? {
    return try? Config.base.asURL()
  }
  
  var path: String {
    switch self {
    case .user: return "v1/users/me"
    case .logout: return "v1/tokens"
    case .withdrawl: return "v1/users/me"
    case .notificationSetting, .updateNotificationSetting: return "v1/users/me/notification-settings"
    }
  }
  
  var method: HTTPMethod {
    switch self {
    case .user: return .get
    case .logout: return .delete
    case .withdrawl: return .delete
    case .notificationSetting: return .get
    case .updateNotificationSetting: return .patch
    }
  }
  
  var task: HTTPTask {
    switch self {
    case .user: return .plain
    case let .logout(param): return .requestJSONEncodable(params: param)
    case .withdrawl: return .plain
    case .notificationSetting: return .plain
    case let .updateNotificationSetting(param): return .requestJSONEncodable(params: param)
    }
  }
  
  var headers: [String : String]? {
    return [
      "Content-Type": "application/json;charset=UTF-8"
    ]
  }
}
