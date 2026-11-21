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
}
