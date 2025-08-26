import UIKit
import FirebaseAuth

class ChatListCell: UITableViewCell {
    
    static let reuseIdentifier = "ChatListCell"
    
    private let chatImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 25
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 17)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let lastMessageLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15)
        label.textColor = .systemGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .systemGray
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .right
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(chatImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(lastMessageLabel)
        contentView.addSubview(timeLabel)
        
        NSLayoutConstraint.activate([
            chatImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 15),
            chatImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            chatImageView.widthAnchor.constraint(equalToConstant: 50),
            chatImageView.heightAnchor.constraint(equalToConstant: 50),
            
            titleLabel.topAnchor.constraint(equalTo: chatImageView.topAnchor, constant: 5),
            titleLabel.leadingAnchor.constraint(equalTo: chatImageView.trailingAnchor, constant: 15),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: timeLabel.leadingAnchor, constant: -10),
            
            lastMessageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5),
            lastMessageLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            lastMessageLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -15),
            
            timeLabel.topAnchor.constraint(equalTo: chatImageView.topAnchor, constant: 5),
            timeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -15)
        ])
    }
    
    func configure(with chat: Chat, userCache: [String: User]?, currentUserID: String?) {
        if chat.isGroupChat {
            titleLabel.text = chat.name ?? "Груповий чат"
            chatImageView.image = UIImage(systemName: "person.3.fill")
        } else {
            if let otherParticipantID = chat.participantIDs.first(where: { $0 != currentUserID }) {
                if let otherUser = userCache?[otherParticipantID] {
                    titleLabel.text = otherUser.displayName
                    chatImageView.image = UIImage(systemName: "person.circle.fill")
                } else {
                    titleLabel.text = "Користувач"
                    chatImageView.image = UIImage(systemName: "person.circle.fill")
                }
            } else {
                titleLabel.text = "Невідомий чат"
                chatImageView.image = UIImage(systemName: "person.circle.fill")
            }
        }
        
        if let lastMsg = chat.lastMessage, let text = lastMsg.text {
            lastMessageLabel.text = text
            timeLabel.text = formatDate(chat.updatedAt)
        } else {
            lastMessageLabel.text = "Новий чат"
            timeLabel.text = ""
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        if Calendar.current.isDateInToday(date) {
            formatter.dateFormat = "HH:mm"
        } else {
            formatter.dateFormat = "dd.MM.yy"
        }
        return formatter.string(from: date)
    }
}
