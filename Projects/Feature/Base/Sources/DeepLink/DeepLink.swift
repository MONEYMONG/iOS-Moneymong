import Foundation

public enum DeepLink: Equatable {
  case invite(code: String, agencyID: Int)
  case ledger
  /// 지정한 소속으로 전환한 뒤 장부 화면을 연다 (푸시 알림 탭).
  case agencyLedger(agencyID: Int)
  case createManualLedger(agencyID: Int)
  case createAgency
}
