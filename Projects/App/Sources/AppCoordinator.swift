import UIKit

import BaseFeature
import MainFeature
import SignFeature
import DesignSystem

final class AppCoordinator: Coordinator {
  weak var navigationController: UINavigationController?
  weak var parentCoordinator: Coordinator?

  private weak var mainTabCoordinator: MainTabBarCoordinator?
  
  init(navigationController: UINavigationController) {
    self.navigationController = navigationController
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
    let signCoordinator = SignCoordinator(
      navigationController: navigationController
    )
    signCoordinator.start(animated: true)
    signCoordinator.parentCoordinator = self
  }
  
  func main(animated: Bool, completion: ((Coordinator) -> Void)? = nil) {
    let mainTabCoordinator = MainTabBarCoordinator(
      navigationController: navigationController
    )
    mainTabCoordinator.start(animated: true)
    mainTabCoordinator.parentCoordinator = self
    self.mainTabCoordinator = mainTabCoordinator
    completion?(mainTabCoordinator)
  }
}
