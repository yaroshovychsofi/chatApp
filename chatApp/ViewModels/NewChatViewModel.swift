import Foundation
import Combine
import Contacts
import FirebaseAuth

class NewChatViewModel: ObservableObject {
    
    @Published var users: [User] = []
    @Published var contacts: [User] = []
    @Published var filteredContacts: [User] = []
    @Published var selectedUsers: [User] = []
    @Published var searchText: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var chatCreatedSuccessfully = false
    @Published var existingChat: Chat?

    private let databaseService: any DatabaseServiceProtocol
    private let contactsService: any ContactsServiceProtocol
    private var allUsers: [User] = []
    private var cancellables = Set<AnyCancellable>()
    
    init(databaseService: any DatabaseServiceProtocol, contactsService: any ContactsServiceProtocol) {
        self.databaseService = databaseService
        self.contactsService = contactsService
        setupBindings()
        fetchAllUsers()
    }
    
    private func setupBindings() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.filterContacts(query: query)
            }
            .store(in: &cancellables)
            
        $selectedUsers
            .sink { [weak self] _ in
            }
            .store(in: &cancellables)
    }
    
    func filterContacts(query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            
        if trimmedQuery.isEmpty {
            filteredContacts = contacts
            return
        }
            
        filteredContacts = contacts.filter { user in
            let displayNameMatch = user.displayName.lowercased().contains(trimmedQuery)
            let phoneNumberMatch = user.phoneNumber?.asE164().lowercased().contains(trimmedQuery) ?? false
            return displayNameMatch || phoneNumberMatch
        }
    }
        
    func createChat() {
        guard !selectedUsers.isEmpty else {
            errorMessage = "Будь ласка, оберіть хоча б одного користувача."
            return
        }
                
        // Додаємо поточного користувача до списку учасників
        guard let currentUserID = Auth.auth().currentUser?.uid else {
            errorMessage = "Помилка: поточний користувач не авторизований."
            return
        }
        
        var participantIDs = selectedUsers.compactMap { $0.id }
        participantIDs.append(currentUserID)
        
        let isGroupChat = selectedUsers.count > 1
        
        isLoading = true
                
        if isGroupChat {
            createNewChat(participants: participantIDs, name: nil, isGroupChat: true)
        } else {
            // Для приватного чату: перевіряємо, чи вже існує
            databaseService.findExistingChat(with: participantIDs) { [weak self] result in
                DispatchQueue.main.async {
                    self?.isLoading = false
                    switch result {
                    case .success(let existingChat):
                        if let chat = existingChat {
                            // Якщо чат існує, встановлюємо існуючий чат і викликаємо успішне завершення
                            self?.existingChat = chat
                            self?.chatCreatedSuccessfully = true
                        } else {
                            // Якщо чат не існує, створюємо новий
                            self?.createNewChat(participants: participantIDs, name: nil, isGroupChat: false)
                        }
                    case .failure(let error):
                        self?.errorMessage = "Помилка при перевірці існуючого чату: \(error.localizedDescription)"
                    }
                }
            }
        }
    }
        
    func createNewChat(participants: [String], name: String?, isGroupChat: Bool) {
        databaseService.createChat(with: participants, name: name, isGroupChat: isGroupChat) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let chat):
                    self?.chatCreatedSuccessfully = true
                    self?.existingChat = chat
                case .failure(let error):
                    self?.errorMessage = "Не вдалося створити чат: \(error.localizedDescription)"
                }
            }
        }
    }
        
    private func fetchAllUsers() {
        isLoading = true
        databaseService.fetchAllUsers { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let users):
                    self?.allUsers = users
                    self?.loadContactsAndMatchUsers()
                case .failure(let error):
                    self?.errorMessage = "Не вдалося завантажити користувачів: \(error.localizedDescription)"
                }
            }
        }
    }
        
    private func loadContactsAndMatchUsers() {
        isLoading = true
        contactsService.requestAccess { [weak self] result in
            guard let self = self else { return }
                
            switch result {
            case .success(true):
                self.contactsService.fetchContacts { result in
                    DispatchQueue.main.async {
                        self.isLoading = false
                        switch result {
                        case .success(let cnContacts):
                            self.matchCNContactsWithUsers(cnContacts)
                        case .failure(let error):
                            self.errorMessage = "Не вдалося завантажити контакти з телефону: \(error.localizedDescription)"
                        }
                    }
                }
            case .success(false):
                DispatchQueue.main.async {
                    self.errorMessage = "Доступ до контактів заборонено. Будь ласка, надайте дозвіл у налаштуваннях."
                    self.isLoading = false
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self.errorMessage = "Помилка запиту дозволу на контакти: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
        
    private func matchCNContactsWithUsers(_ cnContacts: [CNContact]) {
        var matchedUsers: [User] = []
            
        let contactPhoneNumbers = Set(cnContacts.flatMap { cnContact -> [String] in
            cnContact.phoneNumbers.map {
                let normalizedNumber = $0.value.stringValue.asE164()
                return normalizedNumber
            }
        })
            
        for user in allUsers {
            if user.id == Auth.auth().currentUser?.uid {
                continue
            }
                
            if let userPhoneNumber = user.phoneNumber {
                let normalizedUserNumber = userPhoneNumber.asE164()

                if contactPhoneNumbers.contains(normalizedUserNumber) {
                    matchedUsers.append(user)
                }
            }
        }
            
        DispatchQueue.main.async {
            self.contacts = matchedUsers.sorted { $0.displayName.lowercased() < $1.displayName.lowercased() }
            self.filteredContacts = self.contacts
        }
    }

    func resetState() {
        chatCreatedSuccessfully = false
        existingChat = nil
        selectedUsers = []
        searchText = ""
        filteredContacts = contacts
        errorMessage = nil
    }
}
