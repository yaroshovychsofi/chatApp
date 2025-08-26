
import Foundation

struct PushToken: Codable, Identifiable {
    let id: String        
    let fcmToken: String
    let createdAt: Date
}
