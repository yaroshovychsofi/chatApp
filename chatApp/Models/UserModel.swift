import Foundation
import FirebaseFirestore
import FirebaseAuth

struct User: Codable, Identifiable {
    @DocumentID var id: String?
    let email: String
    let displayName: String
    var photoURL: String?
    var status: String
    var isOnline: Bool
    var lastSeen: Date
    var fcmToken: String?
    var settings: UserSettings
    let phoneNumber: String?
    var isEmailVerified: Bool {
        return Auth.auth().currentUser?.isEmailVerified ?? false
    }
}
