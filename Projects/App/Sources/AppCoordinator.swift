import UIKit

import BaseFeature
import MainFeature
import SignFeature
import DesignSystem

final class AppCoordinator: Coordinator {
  weak var navigationController: UINavigationController?
  weak var parentCoordinator: Coordinator?

  private let deepLinkRouter: DeepLinkRouter?
  private weak var mainTabCoordinator: MainTabBarCoordinator?
  
  init(navigationController: UINavigationController, deepLinkRouter: DeepLinkRouter?) {
    self.navigationController = navigationController
    self.deepLinkRouter = deepLinkRouter
  }

  func start(animated: Bool) {
    sign(animated: animated)
  }
  
  func move(to scene: Scene) {
    switch scene {
    case .main:
      main(animated: true)
    case .login:
      sign(animated: true)
    case .ledger, .createManualLedger, .createAgency:
      if let mainTabCoordinator {
        mainTabCoordinator.move(to: scene)
      } else {
        main(animated: true) { $0.move(to: scene) }
      }
    }
  }
}

extension AppCoordinator {
  func sign(animated: Bool) {
    deepLinkRouter?.deactivate()
    let signCoordinator = SignCoordinator(
      navigationController: navigationController
    )
    signCoordinator.start(animated: true)
    signCoordinator.parentCoordinator = self
  }
  
  func main(animated: Bool, completion: ((Coordinator) -> Void)? = nil) {
    deepLinkRouter?.deactivate()

    guard let deepLinkRouter else {
      showMain(animated: animated, completion: completion)
      return
    }
    deepLinkRouter.prepareForMain { [weak self] in
      self?.showMain(animated: animated, completion: completion)
    }
  }

  private func showMain(animated: Bool, completion: ((Coordinator) -> Void)?) {
    let mainTabCoordinator = MainTabBarCoordinator(
      navigationController: navigationController
    )
    mainTabCoordinator.onReady = { [weak self] in
      guard let self else { return }
      self.deepLinkRouter?.activate(coordinator: self)
    }
    mainTabCoordinator.start(animated: true)
    mainTabCoordinator.parentCoordinator = self
    self.mainTabCoordinator = mainTabCoordinator
    completion?(mainTabCoordinator)
  }
}
