import Foundation

public enum DeepLink: Equatable {
  case invite(code: String, agencyID: Int)
  case ledger
  case createManualLedger(agencyID: Int)
  case createAgency
}
