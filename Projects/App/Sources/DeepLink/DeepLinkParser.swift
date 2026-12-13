import Foundation

import BaseFeature
import Utility

struct DeepLinkParser {
  private let widgetScheme = "widget"

  func parse(url: URL, selectedAgencyID: Int?) -> DeepLink? {
    guard url.scheme == widgetScheme, let destination = url.host else { return nil }

    switch destination {
    case "LedgerDetail":
      return .ledger
    case "CreateLedger":
      guard let selectedAgencyID else { return nil }
      return .createManualLedger(agencyID: selectedAgencyID)
    case "CreateAgency":
      return .createAgency
    default:
      return nil
    }
  }

  func parse(userActivity: NSUserActivity) -> DeepLink? {
    guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
          let url = userActivity.webpageURL,
          url.path == Config.invitationPath,
          let components = URLComponents(url: url, resolvingAgainstBaseURL: true) else { return nil }

    let queryItems = components.queryItems ?? []
    guard let code = queryItems.first(where: { $0.name == "code" })?.value, !code.isEmpty,
          let agencyID = queryItems.first(where: { $0.name == "agencyID" })?.value.flatMap(Int.init)
    else { return nil }

    return .invite(code: code, agencyID: agencyID)
  }

  /// 푸시 알림의 `userInfo`(FCM `data`)를 해석한다.
  /// FCM `data` 값은 모두 문자열로 오므로 `agencyId`는 문자열·숫자를 모두 받는다.
  func parse(userInfo: [AnyHashable: Any]) -> DeepLink? {
    guard let screen = userInfo["screen"] as? String else { return nil }

    switch screen {
    case "LEDGER":
      guard let agencyID = intValue(userInfo["agencyId"]) else { return .ledger }
      return .agencyLedger(agencyID: agencyID)
    default:
      return nil
    }
  }

  private func intValue(_ value: Any?) -> Int? {
    switch value {
    case let value as Int: return value
    case let value as String: return Int(value)
    case let value as NSNumber: return value.intValue
    default: return nil
    }
  }
}
