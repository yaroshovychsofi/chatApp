import Foundation
import Combine
import FirebaseFirestore
import SocketIO

class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var errorMessage: String?
    @Published var chatTitle: String?
    
    private let chatId: String
    private let databaseService: FirestoreDatabaseService
    private var messagesListener: AnyCancellable?
    
    private var manager: SocketManager
    private var socket: SocketIOClient
    
    init(chatId: String, databaseService: FirestoreDatabaseService) {
        self.chatId = chatId
        self.databaseService = databaseService
        self.manager = SocketManager(socketURL: URL(string: "ВАША_URL_СЕРВЕРА")!, config: [.log(true), .compress])
        self.socket = self.manager.defaultSocket
        setupSocketEvents()
        fetchMessages()
        fetchChatDetails()
    }
    
    deinit {
        socket.disconnect()
        messagesListener?.cancel()
    }
    
    func connect() {
        socket.connect()
    }
    
    private func setupSocketEvents() {
        socket.on(clientEvent: .connect) { [weak self] _, _ in
            guard let self = self else { return }
            self.socket.emit("joinChat", self.chatId)
        }
        
        socket.on("newMessage") { [weak self] data, _ in
            guard let self = self,
                  let dict = data[0] as? [String: Any],
                  let messageId = dict["id"] as? String,
                  let text = dict["text"] as? String,
                  let senderId = dict["senderId"] as? String,
                  let timestamp = dict["createdAt"] as? Double else {
                return
            }
            
            let newMessage = Message(
                id: messageId,
                chatId: self.chatId,
                senderId: senderId,
                text: text,
                createdAt: Date(timeIntervalSince1970: timestamp),
                isRead: false
            )
            
            self.messages.append(newMessage)
        }
    }
    
    func sendMessage(text: String, senderID: String) {
        let message = ["chatId": chatId, "text": text, "senderId": senderID] as [String: Any]
        socket.emit("sendMessage", message)
    }
    
    private func fetchMessages() {
        messagesListener = databaseService.getMessagesListener(for: chatId) { [weak self] result in
            switch result {
            case .success(let messages):
                self?.messages = messages
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
            }
        }
    }
    
    private func fetchChatDetails() {
        databaseService.getChat(by: chatId) { [weak self] result in
            switch result {
            case .success(let chat):
                self?.chatTitle = chat.name
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
            }
        }
    }
}
