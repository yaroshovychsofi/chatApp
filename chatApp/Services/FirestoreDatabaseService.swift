import Foundation
import FirebaseFirestore
import Combine
import FirebaseAuth

class FirestoreDatabaseService: DatabaseServiceProtocol {
    
    private let db = Firestore.firestore()
    
    func fetchUser(by id: String, completion: @escaping (Result<User, Error>) -> Void) {
        db.collection("users").document(id).getDocument(as: User.self) { result in
            completion(result)
        }
    }
    
    func updateUserProfile(userID: String, data: [String: Any], completion: @escaping (Result<Void, Error>) -> Void) {
        db.collection("users").document(userID).updateData(data) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func fetchAllUsers(completion: @escaping (Result<[User], Error>) -> Void) {
        db.collection("users").getDocuments { (querySnapshot, error) in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let documents = querySnapshot?.documents else {
                completion(.success([]))
                return
            }
            
            let users = documents.compactMap { document -> User? in
                try? document.data(as: User.self)
            }
            completion(.success(users))
        }
    }
    
    func fetchUsers(byPhoneNumbers phoneNumbers: [String], completion: @escaping (Result<[User], Error>) -> Void) {
        db.collection("users")
            .whereField("phoneNumber", in: phoneNumbers)
            .getDocuments { querySnapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                guard let documents = querySnapshot?.documents else {
                    completion(.success([]))
                    return
                }
                let users = documents.compactMap { try? $0.data(as: User.self) }
                completion(.success(users))
            }
    }
    
    func getChatsListener(for userID: String, completion: @escaping (Result<[Chat], Error>) -> Void) -> AnyCancellable {
        let publisher = PassthroughSubject<[Chat], Error>()
        
        let listener = db.collection("chats")
            .whereField("participantIDs", arrayContains: userID)
            .addSnapshotListener { querySnapshot, error in
                if let error = error {
                    publisher.send(completion: .failure(error))
                    return
                }
                
                guard let documents = querySnapshot?.documents else {
                    publisher.send([])
                    return
                }
                
                let chats = documents.compactMap { try? $0.data(as: Chat.self) }
                publisher.send(chats)
            }
        
        return AnyCancellable {
            listener.remove()
        }
    }
    
    func createChat(with participants: [String], name: String?, isGroupChat: Bool, completion: @escaping (Result<Chat, Error>) -> Void) {
        let chatRef = db.collection("chats").document()
        
        var privateChatKey: String? = nil
        if !isGroupChat && participants.count == 2 {
            let sortedParticipants = participants.sorted()
            privateChatKey = sortedParticipants.joined(separator: "_")
        }
        
        let newChat = Chat(
            id: chatRef.documentID,
            participantIDs: participants,
            createdAt: Date(),
            updatedAt: Date(),
            lastMessage: nil,
            name: name,
            isGroupChat: isGroupChat,
            privateChatKey: privateChatKey
        )
        
        do {
            try chatRef.setData(from: newChat) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    chatRef.getDocument(as: Chat.self) { result in
                        completion(result)
                    }
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    
    func findExistingChat(with participants: [String], completion: @escaping (Result<Chat?, Error>) -> Void) {
        guard participants.count == 2 else {
            completion(.success(nil))
            return
        }
        
        let sortedParticipants = participants.sorted()
        let privateKey = sortedParticipants.joined(separator: "_")
        
        db.collection("chats")
            .whereField("isGroupChat", isEqualTo: false)
            .whereField("privateChatKey", isEqualTo: privateKey)
            .getDocuments { (snapshot, error) in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                if let document = snapshot?.documents.first {
                    do {
                        let chat = try document.data(as: Chat.self)
                        completion(.success(chat))
                    } catch {
                        completion(.failure(error))
                    }
                } else {
                    completion(.success(nil))
                }
            }
    }
    
    func getMessagesListener(for chatID: String, completion: @escaping (Result<[Message], Error>) -> Void) -> AnyCancellable {
        let publisher = PassthroughSubject<[Message], Error>()
        
        let listener = db.collection("chats").document(chatID).collection("messages")
            .order(by: "createdAt", descending: false)
            .addSnapshotListener { querySnapshot, error in
                if let error = error {
                    publisher.send(completion: .failure(error))
                    return
                }
                
                guard let documents = querySnapshot?.documents else {
                    publisher.send([])
                    return
                }
                
                let messages = documents.compactMap { try? $0.data(as: Message.self) }
                publisher.send(messages)
            }
        
        return AnyCancellable {
            listener.remove()
        }
    }
    
    func sendMessage(message: Message, to chatID: String, completion: @escaping (Result<Void, Error>) -> Void) {
        let messageRef = db.collection("chats").document(chatID).collection("messages").document(message.id)
        
        do {
            try messageRef.setData(from: message) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    do {
                        let encodedMessage = try Firestore.Encoder().encode(message)
                        self.db.collection("chats").document(chatID).updateData([
                            "lastMessage": encodedMessage,
                            "updatedAt": FieldValue.serverTimestamp()
                        ]) { updateError in
                            if let updateError = updateError {
                                completion(.failure(updateError))
                            } else {
                                completion(.success(()))
                            }
                        }
                    } catch {
                        completion(.failure(error))
                    }
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    func updateMessage(message: Message, in chatID: String, completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            try db.collection("chats").document(chatID).collection("messages").document(message.id).setData(from: message, merge: true) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    
    
    func getChat(by id: String, completion: @escaping (Result<Chat, Error>) -> Void) {
        db.collection("chats").document(id).getDocument(as: Chat.self) { result in
            completion(result)
        }
    }
}
