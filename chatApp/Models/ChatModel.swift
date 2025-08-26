
import Foundation
import FirebaseFirestore

struct Chat: Codable, Identifiable {
    @DocumentID var id: String?
    let participantIDs: [String]
    let createdAt: Date
    var updatedAt: Date
    var lastMessage: Message?
    var name: String?
    var isGroupChat: Bool
    var privateChatKey: String?

}
