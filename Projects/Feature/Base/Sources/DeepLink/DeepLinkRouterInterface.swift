import Foundation

public protocol DeepLinkRouterInterface: AnyObject {
  var pendingDeepLink: DeepLink? { get }

  func handle(_ deepLink: DeepLink)
}
