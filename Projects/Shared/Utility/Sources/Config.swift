import Foundation

public enum ServerEnvironment: String {
  case dev
  case prod

  /// 앱 타깃 Info.plist의 `SERVER_ENVIRONMENT` 값(빌드 설정에서 주입)을 읽는다.
  /// 키가 없는 번들(Demo 앱, 테스트 등)에서는 빌드 구성에 따라 기본값을 사용한다.
  static var current: ServerEnvironment {
    if let value = Bundle.main.object(forInfoDictionaryKey: "SERVER_ENVIRONMENT") as? String,
       let environment = ServerEnvironment(rawValue: value.lowercased()) {
      return environment
    }
#if DEBUG
    return .dev
#else
    return .prod
#endif
  }
}

public enum Config {
  public static let environment = ServerEnvironment.current

  public static var webBase: String {
    switch environment {
    case .dev: return "https://dev.moneymong.site"
    case .prod: return "https://prod.moneymong.site"
    }
  }

  public static var base: String { webBase + "/api/" }

  public static let invitationPath = "/invite"

  public static func invitationURL(code: String, agencyID: Int) -> String? {
    var components = URLComponents(string: webBase + invitationPath)
    components?.queryItems = [
      URLQueryItem(name: "code", value: code),
      URLQueryItem(name: "agencyID", value: String(agencyID))
    ]
    return components?.url?.absoluteString
  }
}
