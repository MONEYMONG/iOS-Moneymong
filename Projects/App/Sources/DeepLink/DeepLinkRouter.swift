import Foundation

import AgencyInterface
import BaseFeature
import LedgerFeatureInterface

final class DeepLinkRouter: DeepLinkRouterInterface {
  private(set) var pendingDeepLink: DeepLink?
  private weak var coordinator: Coordinator?

  private let confirmCertificateCodeUseCase: ConfirmCertificateCodeUseCaseInterface
  private let ledgerService: LedgerServiceInterface

  init(
    confirmCertificateCodeUseCase: ConfirmCertificateCodeUseCaseInterface,
    ledgerService: LedgerServiceInterface
  ) {
    self.confirmCertificateCodeUseCase = confirmCertificateCodeUseCase
    self.ledgerService = ledgerService
  }

  func handle(_ deepLink: DeepLink) {
    guard let coordinator else {
      pendingDeepLink = deepLink
      return
    }
    perform(deepLink, with: coordinator)
  }

  func prepareForMain(completion: @escaping () -> Void) {
    guard case let .invite(code, agencyID) = pendingDeepLink else {
      completion()
      return
    }
    pendingDeepLink = nil

    Task { [confirmCertificateCodeUseCase] in
      _ = try? await confirmCertificateCodeUseCase.execute(code: code, agencyID: agencyID)
      await MainActor.run { completion() }
    }
  }

  func activate(coordinator: Coordinator) {
    self.coordinator = coordinator

    guard let deepLink = pendingDeepLink else { return }
    pendingDeepLink = nil
    perform(deepLink, with: coordinator)
  }

  func deactivate() {
    coordinator = nil
  }

  private func perform(_ deepLink: DeepLink, with coordinator: Coordinator) {
    switch deepLink {
    case let .invite(code, agencyID):
      coordinator.move(to: .ledger)
      joinAgency(code: code, agencyID: agencyID)
    case .ledger:
      coordinator.move(to: .ledger)
    case let .createManualLedger(agencyID):
      coordinator.move(to: .createManualLedger(agencyID))
    case .createAgency:
      coordinator.move(to: .createAgency)
    }
  }

  private func joinAgency(code: String, agencyID: Int) {
    Task { [confirmCertificateCodeUseCase, ledgerService] in
      guard let agency = try? await confirmCertificateCodeUseCase.execute(code: code, agencyID: agencyID) else { return }
      await MainActor.run { ledgerService.agency.updateAgency(agency) }
    }
  }
}
