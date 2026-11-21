import Foundation

import LedgerFeatureInterface
import AgencyInterface
import BaseDomain
import BaseFeature
import UserInterface
import Utility

import ReactorKit

public final class LedgerReactor: Reactor {
  
  public enum Action {
    case requestMyAgencies
  }
  
  public enum Mutation {
    case setAgency(Agency?)
    case setError(MoneyMongError)
    case setLoading(Bool)
  }
  
  public struct State {
    @Pulse var agency: Agency?
    @Pulse var error: MoneyMongError?
    @Pulse var isLoading: Bool = false
  }
  
  public let initialState = State()
  
  private let service: LedgerServiceInterface
  
  private let getMyAgencyUseCase: GetMyAgencyUseCaseInterface
  private let getSelectedAgencyUseCase: GetSelectedAgencyUseCaseInterface
  private let updateSelectedAgencyUseCase: UpdateSelectedAgencyUseCaseInterface
  
  init(
    getMyAgencyUseCase: GetMyAgencyUseCaseInterface,
    getSelectedAgencyUseCase: GetSelectedAgencyUseCaseInterface,
    updateSelectedAgencyUseCase: UpdateSelectedAgencyUseCaseInterface,
    ledgerService: LedgerServiceInterface
  ) {
    self.getMyAgencyUseCase = getMyAgencyUseCase
    self.getSelectedAgencyUseCase = getSelectedAgencyUseCase
    self.updateSelectedAgencyUseCase = updateSelectedAgencyUseCase
    self.service = ledgerService
  }
  
  public func mutate(action: Action) -> Observable<Mutation> {
    switch action {
    case .requestMyAgencies:
      return .concat(
        .just(.setLoading(true)),
        requestMyAgenciesMutation(),
        .just(.setLoading(false))
      )
    }
  }

  private func requestMyAgenciesMutation() -> Observable<Mutation> {
    return .task { try await getMyAgencyUseCase.execute() }
      .take(until: service.agency.event)
      .map { [weak self] agencies -> Agency? in
        let selectedID = self?.getSelectedAgencyUseCase.execute()
        return agencies.first(where: { $0.id == selectedID }) ?? agencies.first
      }
      .do(onNext: { [weak self] agency in
        guard let agency else { return }
        self?.applySelected(agency)
      })
      .map { .setAgency($0) }
      .catch { .just(.setError($0.toMMError)) }
  }

  private func applySelected(_ agency: Agency) {
    updateSelectedAgencyUseCase.execute(id: agency.id)
    service.agency.updateAgency(agency)
  }
  
  public func reduce(state: State, mutation: Mutation) -> State {
    var newState = state
    switch mutation {
    case let .setAgency(agency):
      newState.agency = agency
    case let .setError(error):
      newState.error = error
    case .setLoading(let isLoading):
      newState.isLoading = isLoading
    }
    
    return newState
  }
  
  public func transform(mutation: Observable<Mutation>) -> Observable<Mutation> {
    let stream = service.agency.event
      .flatMap { event -> Observable<Mutation> in
        switch event {
        case let .update(agency):
          return .just(.setAgency(agency))
        }
      }
    return .merge(stream, mutation)
  }
}
