
import Foundation

struct Message: Codable, Identifiable {
    let id: String
    let chatId: String
    let senderId: String
    var text: String?
    var mediaURL: String?         
    var mediaType: MediaType?
    var createdAt: Date
    var editedAt: Date?
    var isRead: Bool
}
