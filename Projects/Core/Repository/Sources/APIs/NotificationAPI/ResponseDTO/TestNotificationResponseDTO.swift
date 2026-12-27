import Foundation

import BaseDomain
import MMNetworkInterface

struct TestNotificationResponseDTO: Responsable {
  struct Delivery: Decodable {
    let deviceId: String?
    let platform: String?
    let status: String?
    let errorCode: String?
  }

  let deliveries: [Delivery]?

  var toEntity: [NotificationDelivery] {
    (deliveries ?? []).map {
      .init(
        deviceID: $0.deviceId,
        platform: $0.platform,
        status: $0.status.flatMap(NotificationDelivery.Status.init(rawValue:)) ?? .unknown,
        errorCode: $0.errorCode
      )
    }
  }
}
