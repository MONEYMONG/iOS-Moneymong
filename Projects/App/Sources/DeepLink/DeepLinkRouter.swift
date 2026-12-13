import Foundation

import AgencyInterface
import BaseDomain
import BaseFeature
import LedgerFeatureInterface
import UserInterface

final class DeepLinkRouter: DeepLinkRouterInterface {
  private(set) var pendingDeepLink: DeepLink?
  private weak var coordinator: Coordinator?

  private let confirmCertificateCodeUseCase: ConfirmCertificateCodeUseCaseInterface
  private let getMyAgencyUseCase: GetMyAgencyUseCaseInterface
  private let updateSelectedAgencyUseCase: UpdateSelectedAgencyUseCaseInterface
  private let ledgerService: LedgerServiceInterface

  init(
    confirmCertificateCodeUseCase: ConfirmCertificateCodeUseCaseInterface,
    getMyAgencyUseCase: GetMyAgencyUseCaseInterface,
    updateSelectedAgencyUseCase: UpdateSelectedAgencyUseCaseInterface,
    ledgerService: LedgerServiceInterface
  ) {
    self.confirmCertificateCodeUseCase = confirmCertificateCodeUseCase
    self.getMyAgencyUseCase = getMyAgencyUseCase
    self.updateSelectedAgencyUseCase = updateSelectedAgencyUseCase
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
    switch pendingDeepLink {
    case let .invite(code, agencyID):
      pendingDeepLink = nil

      Task { [confirmCertificateCodeUseCase] in
        _ = try? await confirmCertificateCodeUseCase.execute(code: code, agencyID: agencyID)
        await MainActor.run { completion() }
      }
    case let .agencyLedger(agencyID):
      // 메인이 뜨기 전에 소속을 바꿔 두면 장부 화면이 처음부터 해당 소속으로 열린다.
      pendingDeepLink = .ledger

      Task { [weak self] in
        _ = await self?.selectAgency(id: agencyID)
        await MainActor.run { completion() }
      }
    default:
      completion()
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
    case let .agencyLedger(agencyID):
      coordinator.move(to: .ledger)
      switchAgency(id: agencyID)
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

  /// 이미 떠 있는 장부 화면의 소속을 바꾼다. 같은 소속이면 장부를 새로 불러오는 효과만 있다.
  private func switchAgency(id agencyID: Int) {
    Task { [weak self, ledgerService] in
      guard let agency = await self?.selectAgency(id: agencyID) else { return }
      await MainActor.run { ledgerService.agency.updateAgency(agency) }
    }
  }

  /// 내 소속 목록에 있는 경우에만 선택된 소속으로 저장한다. 탈퇴·삭제된 소속이면 nil.
  private func selectAgency(id agencyID: Int) async -> Agency? {
    guard let agency = try? await getMyAgencyUseCase.execute().first(where: { $0.id == agencyID }) else {
      return nil
    }
    updateSelectedAgencyUseCase.execute(id: agency.id)
    return agency
  }
}
