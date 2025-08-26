import Foundation
import UIKit
import Combine
import Contacts

class DIContainer {
    
    private let authService: AuthServiceProtocol
    private let firestoreDatabaseService: FirestoreDatabaseService
    private let firebaseStorageService: FirebaseStorageService
    private let contactsService: ContactsServiceProtocol
    
    private lazy var authViewModel: AuthViewModel = {
        let viewModel = AuthViewModel(authService: self.authService, router: nil)
        return viewModel
    }()
    
    private lazy var chatsListViewModel: ChatsListViewModel = {
        let viewModel = ChatsListViewModel(databaseService: self.firestoreDatabaseService)
        return viewModel
    }()
    
    private lazy var newChatViewModel: NewChatViewModel = {
        let viewModel = NewChatViewModel(databaseService: self.firestoreDatabaseService, contactsService: self.contactsService)
        return viewModel
    }()
    
    init() {
        self.firestoreDatabaseService = FirestoreDatabaseService()
        self.firebaseStorageService = FirebaseStorageService()
        self.authService = FirebaseAuthService(databaseService: self.firestoreDatabaseService)
        self.contactsService = ContactsService(databaseService: self.firestoreDatabaseService)
    }
    
    
    func getAuthService() -> AuthServiceProtocol {
        return authService
    }
    
    func getFirestoreDatabaseService() -> FirestoreDatabaseService {
        return firestoreDatabaseService
    }
    
    func getAuthViewModel() -> AuthViewModel {
        return authViewModel
    }
    
    func getNewChatViewModel() -> NewChatViewModel {
        return newChatViewModel
    }
    
    func getChatViewModel(chat: Chat) -> ChatViewModel? {
        guard let chatId = chat.id else {
            return nil
        }
        return ChatViewModel(chatId: chatId, databaseService: self.firestoreDatabaseService)
    }
}
