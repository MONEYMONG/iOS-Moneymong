
public protocol LocalStorageInterface: AnyObject {
  var recentLoginType: String? { get set }
  var selectedAgency: Int? { get set }
  var userID: Int? { get set }
  var ledgerDateRange: [String:Int]? { get set }
  
  var accessToken: String? { get set }
  var refreshToken: String? { get set }
  var socialAccessToken: String? { get set }
  
  /// 푸시 토큰 등록용 기기 식별자. 없으면 새로 만들어 저장한다. 로그아웃해도 지워지지 않는다.
  var deviceID: String { get }
  
  func removeAll()
  func saveCurrentLedgerInfo(agencyName: String, totalBalance: Int)
  func deleteCurrentLedgerInfo()
}
