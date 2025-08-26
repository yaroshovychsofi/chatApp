import Foundation
import Combine
import FirebaseAuth

class ChatsListViewModel: ObservableObject {
    
    @Published var chats: [Chat] = []
    @Published var errorMessage: String?
    
    private let databaseService: DatabaseServiceProtocol
    private var listenerCancellable: AnyCancellable?
    private var currentUserID: String?
    
    private var allChats: [Chat] = []
    
    init(databaseService: DatabaseServiceProtocol) {
        self.databaseService = databaseService
        self.currentUserID = Auth.auth().currentUser?.uid
        fetchChats()
    }
    
    func fetchChats() {
        guard let userID = currentUserID else {
            errorMessage = "Користувач не авторизований."
            return
        }
        
        listenerCancellable = databaseService.getChatsListener(for: userID) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let fetchedChats):
                    self?.allChats = fetchedChats
                    self?.chats = fetchedChats.sorted { $0.updatedAt > $1.updatedAt }
                    self?.printChatDetails()
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func searchChats(query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        if trimmedQuery.isEmpty {
            chats = allChats
            return
        }
        
        chats = allChats.filter { chat in
            let chatNameContainsQuery = chat.name?.lowercased().contains(trimmedQuery) ?? false
            return chatNameContainsQuery
        }
    }
    
    private func printChatDetails() {
        print("--- Завантажені чати: (\(chats.count)) ---")
        for chat in chats {
            print("Chat ID: \(chat.id ?? "N/A")")
            print("  Учасники: \(chat.participantIDs.joined(separator: ", "))")
            print("  Груповий чат: \(chat.isGroupChat)")
            if let name = chat.name {
                print("  Назва чату: \(name)")
            } else {
                print("  Назва чату: Приватний чат")
            }
            if let lastMessage = chat.lastMessage {
                print("  Останнє повідомлення: \(lastMessage.text)")
            } else {
                print("  Останнє повідомлення: (немає)")
            }
            print("---------------------------------------")
        }
    }
    
    deinit {
        listenerCancellable?.cancel()
    }
}
