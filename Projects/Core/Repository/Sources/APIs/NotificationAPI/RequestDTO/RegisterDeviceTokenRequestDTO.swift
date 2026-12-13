import Foundation

struct RegisterDeviceTokenRequestDTO: Encodable {
  let deviceId: String
  let token: String
  let platform: String
}
