import UIKit

class MessageCell: UITableViewCell {
    
    static let reuseIdentifier = "MessageCell"
    
    private let messageBubbleView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 15
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11)
        label.textColor = .lightGray
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .right
        return label
    }()
    
    private let statusImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .systemBlue
        return imageView
    }()
    
    private var leadingConstraint: NSLayoutConstraint!
    private var trailingConstraint: NSLayoutConstraint!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        contentView.addSubview(messageBubbleView)
        messageBubbleView.addSubview(messageLabel)
        messageBubbleView.addSubview(timeLabel)
        messageBubbleView.addSubview(statusImageView)
        
        NSLayoutConstraint.activate([
            messageBubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            messageBubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            messageBubbleView.widthAnchor.constraint(lessThanOrEqualToConstant: 250),
            
            messageLabel.topAnchor.constraint(equalTo: messageBubbleView.topAnchor, constant: 10),
            messageLabel.leadingAnchor.constraint(equalTo: messageBubbleView.leadingAnchor, constant: 15),
            messageLabel.trailingAnchor.constraint(equalTo: messageBubbleView.trailingAnchor, constant: -15),
            
            timeLabel.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 5),
            timeLabel.leadingAnchor.constraint(equalTo: messageBubbleView.leadingAnchor, constant: 15),
            timeLabel.bottomAnchor.constraint(equalTo: messageBubbleView.bottomAnchor, constant: -10),
            timeLabel.widthAnchor.constraint(equalToConstant: 50),
            
            statusImageView.leadingAnchor.constraint(equalTo: timeLabel.trailingAnchor, constant: 5),
            statusImageView.centerYAnchor.constraint(equalTo: timeLabel.centerYAnchor),
            statusImageView.widthAnchor.constraint(equalToConstant: 15),
            statusImageView.heightAnchor.constraint(equalToConstant: 15)
        ])
        
        leadingConstraint = messageBubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20)
        trailingConstraint = messageBubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20)
    }
    
    func configure(with message: Message, isSender: Bool) {
        messageLabel.text = message.text
        timeLabel.text = formatDate(message.createdAt)
        
        if isSender {
            messageBubbleView.backgroundColor = UIColor(red: 0.5, green: 0.2, blue: 0.9, alpha: 1.0)
            messageLabel.textColor = .white
            timeLabel.textColor = .white
            statusImageView.tintColor = .white
            statusImageView.image = UIImage(systemName: "checkmark.circle.fill")
            
            leadingConstraint.isActive = false
            trailingConstraint.isActive = true
            
            messageLabel.trailingAnchor.constraint(equalTo: messageBubbleView.trailingAnchor, constant: -15).isActive = true
            timeLabel.trailingAnchor.constraint(equalTo: messageBubbleView.trailingAnchor, constant: -15).isActive = true
            statusImageView.trailingAnchor.constraint(equalTo: messageBubbleView.trailingAnchor, constant: -15).isActive = true
            
            messageLabel.leadingAnchor.constraint(lessThanOrEqualTo: messageBubbleView.leadingAnchor, constant: 15).isActive = false
        } else {
            messageBubbleView.backgroundColor = .systemGray5
            messageLabel.textColor = .black
            timeLabel.textColor = .darkGray
            statusImageView.image = nil
            
            leadingConstraint.isActive = true
            trailingConstraint.isActive = false
            
            messageLabel.leadingAnchor.constraint(equalTo: messageBubbleView.leadingAnchor, constant: 15).isActive = true
            timeLabel.leadingAnchor.constraint(equalTo: messageBubbleView.leadingAnchor, constant: 15).isActive = true
            statusImageView.leadingAnchor.constraint(equalTo: messageBubbleView.leadingAnchor, constant: 15).isActive = false
            
            messageLabel.trailingAnchor.constraint(greaterThanOrEqualTo: messageBubbleView.trailingAnchor, constant: -15).isActive = false
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}
