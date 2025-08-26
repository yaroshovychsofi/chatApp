import Foundation
import Combine

protocol DatabaseServiceProtocol {
    
    func fetchUser(by id: String, completion: @escaping (Result<User, Error>) -> Void)
    
    func updateUserProfile(userID: String, data: [String: Any], completion: @escaping (Result<Void, Error>) -> Void)
    
    func fetchAllUsers(completion: @escaping (Result<[User], Error>) -> Void)
    
    func fetchUsers(byPhoneNumbers phoneNumbers: [String], completion: @escaping (Result<[User], Error>) -> Void)
    
    
    func getChatsListener(for userID: String, completion: @escaping (Result<[Chat], Error>) -> Void) -> AnyCancellable
    
    func createChat(with participants: [String], name: String?, isGroupChat: Bool, completion: @escaping (Result<Chat, Error>) -> Void)
    
    func findExistingChat(with participants: [String], completion: @escaping (Result<Chat?, Error>) -> Void)
        
    func getMessagesListener(for chatID: String, completion: @escaping (Result<[Message], Error>) -> Void) -> AnyCancellable
    
    func sendMessage(message: Message, to chatID: String, completion: @escaping (Result<Void, Error>) -> Void)
    
    func updateMessage(message: Message, in chatID: String, completion: @escaping (Result<Void, Error>) -> Void)
    func getChat(by id: String, completion: @escaping (Result<Chat, Error>) -> Void)

}
