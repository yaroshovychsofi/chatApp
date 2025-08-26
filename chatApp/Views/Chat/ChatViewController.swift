import UIKit
import Combine
import FirebaseAuth

class ChatViewController: UIViewController {
    
    
    private let viewModel: ChatViewModel
    private weak var router: Router?
    private var cancellables = Set<AnyCancellable>()
    
    private var inputBarBottomConstraint: NSLayoutConstraint!
    
    
    private let messagesTableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(MessageCell.self, forCellReuseIdentifier: MessageCell.reuseIdentifier)
        tableView.separatorStyle = .none
        tableView.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        tableView.allowsSelection = false
        tableView.keyboardDismissMode = .interactive
        return tableView
    }()
    
    private let inputBarView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let messageTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Напишіть повідомлення..."
        textField.borderStyle = .roundedRect
        textField.backgroundColor = .white
        textField.layer.cornerRadius = 20
        textField.clipsToBounds = true
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private lazy var attachmentButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "paperclip"), for: .normal)
        button.tintColor = .systemGray
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private lazy var cameraButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "camera"), for: .normal)
        button.tintColor = .systemGray
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private lazy var sendButton: UIButton = {
        let button = UIButton(type: .system)
        let imageConfig = UIImage.SymbolConfiguration(weight: .bold)
        button.setImage(UIImage(systemName: "arrow.up.circle.fill", withConfiguration: imageConfig), for: .normal)
        button.tintColor = .systemBlue
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(didTapSendButton), for: .touchUpInside)
        return button
    }()
    
    
    init(viewModel: ChatViewModel, router: Router) {
        self.viewModel = viewModel
        self.router = router
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        let profileImageView = UIImageView(image: UIImage(systemName: "person.circle.fill"))
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.clipsToBounds = true
        profileImageView.layer.cornerRadius = 20
        profileImageView.tintColor = .systemGray
        profileImageView.widthAnchor.constraint(equalToConstant: 40).isActive = true
        profileImageView.heightAnchor.constraint(equalToConstant: 40).isActive = true
        
        let titleStackView = UIStackView()
        titleStackView.axis = .vertical
        titleStackView.alignment = .leading
        titleStackView.spacing = 2
        
        let nameLabel = UILabel()
        nameLabel.font = UIFont.boldSystemFont(ofSize: 17)
        nameLabel.text = "Sebastian Rudiger"
        
        let statusLabel = UILabel()
        statusLabel.font = UIFont.systemFont(ofSize: 13)
        statusLabel.textColor = .systemGreen
        statusLabel.text = "Online"
        
        titleStackView.addArrangedSubview(nameLabel)
        titleStackView.addArrangedSubview(statusLabel)
        
        let customTitleView = UIStackView(arrangedSubviews: [profileImageView, titleStackView])
        customTitleView.axis = .horizontal
        customTitleView.alignment = .center
        customTitleView.spacing = 10
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: customTitleView)
        
        let videoCallButton = UIBarButtonItem(image: UIImage(systemName: "video.fill"), style: .plain, target: self, action: nil)
        let phoneCallButton = UIBarButtonItem(image: UIImage(systemName: "phone.fill"), style: .plain, target: self, action: nil)
        let menuButton = UIBarButtonItem(image: UIImage(systemName: "ellipsis"), style: .plain, target: self, action: nil)
        navigationItem.rightBarButtonItems = [menuButton, phoneCallButton, videoCallButton]
        
        view.addSubview(messagesTableView)
        view.addSubview(inputBarView)
        
        inputBarView.addSubview(attachmentButton)
        inputBarView.addSubview(messageTextField)
        inputBarView.addSubview(cameraButton)
        inputBarView.addSubview(sendButton)
        
        inputBarBottomConstraint = inputBarView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        
        NSLayoutConstraint.activate([
            messagesTableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            messagesTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            messagesTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            messagesTableView.bottomAnchor.constraint(equalTo: inputBarView.topAnchor),
            
            inputBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            inputBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            inputBarView.heightAnchor.constraint(equalToConstant: 60),
            inputBarBottomConstraint,
            
            attachmentButton.leadingAnchor.constraint(equalTo: inputBarView.leadingAnchor, constant: 10),
            attachmentButton.centerYAnchor.constraint(equalTo: inputBarView.centerYAnchor),
            attachmentButton.widthAnchor.constraint(equalToConstant: 30),
            attachmentButton.heightAnchor.constraint(equalToConstant: 30),
            
            messageTextField.leadingAnchor.constraint(equalTo: attachmentButton.trailingAnchor, constant: 10),
            messageTextField.centerYAnchor.constraint(equalTo: inputBarView.centerYAnchor),
            messageTextField.heightAnchor.constraint(equalToConstant: 40),
            
            cameraButton.leadingAnchor.constraint(equalTo: messageTextField.trailingAnchor, constant: 10),
            cameraButton.centerYAnchor.constraint(equalTo: inputBarView.centerYAnchor),
            cameraButton.widthAnchor.constraint(equalToConstant: 30),
            cameraButton.heightAnchor.constraint(equalToConstant: 30),
            
            sendButton.leadingAnchor.constraint(equalTo: cameraButton.trailingAnchor, constant: 10),
            sendButton.trailingAnchor.constraint(equalTo: inputBarView.trailingAnchor, constant: -10),
            sendButton.centerYAnchor.constraint(equalTo: inputBarView.centerYAnchor),
            sendButton.widthAnchor.constraint(equalToConstant: 30),
            sendButton.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    
    private func setupBindings() {
        viewModel.$messages
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.messagesTableView.reloadData()
                self?.scrollToBottom()
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                if let message = message {
                    self?.showErrorAlert(message: message)
                }
            }
            .store(in: &cancellables)
        
        viewModel.$chatTitle
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newTitle in
                if let stackView = self?.navigationItem.leftBarButtonItem?.customView as? UIStackView,
                   let nameLabelContainer = stackView.arrangedSubviews[1] as? UIStackView,
                   let actualNameLabel = nameLabelContainer.arrangedSubviews[0] as? UILabel {
                    actualNameLabel.text = newTitle
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Keyboard Handling
    
    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue,
              let animationDuration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber else {
            return
        }
        
        let keyboardHeight = keyboardFrame.cgRectValue.height
        let bottomSafeAreaInset = view.safeAreaInsets.bottom
        let adjustedKeyboardHeight = keyboardHeight - bottomSafeAreaInset
        
        inputBarBottomConstraint.constant = -adjustedKeyboardHeight
        
        UIView.animate(withDuration: animationDuration.doubleValue) {
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.scrollToBottom()
        }
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        guard let userInfo = notification.userInfo,
              let animationDuration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber else {
            return
        }
        
        inputBarBottomConstraint.constant = 0
        
        UIView.animate(withDuration: animationDuration.doubleValue) {
            self.view.layoutIfNeeded()
        }
    }
    
    
    @objc private func didTapSendButton() {
        guard let text = messageTextField.text, !text.isEmpty else { return }
        guard let currentUserID = FirebaseAuth.Auth.auth().currentUser?.uid else {
            showErrorAlert(message: "Користувач не авторизований для надсилання повідомлень.")
            return
        }
        viewModel.sendMessage(text: text, senderID: currentUserID)
        messageTextField.text = ""
    }
    
    
    private func scrollToBottom() {
        guard !viewModel.messages.isEmpty else { return }
        let indexPath = IndexPath(row: viewModel.messages.count - 1, section: 0)
        messagesTableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Помилка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true)
    }
}


extension ChatViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.messages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: MessageCell.reuseIdentifier, for: indexPath) as? MessageCell else {
            return UITableViewCell()
        }
        let message = viewModel.messages[indexPath.row]
        let isSender = (message.senderId == FirebaseAuth.Auth.auth().currentUser?.uid)
        cell.configure(with: message, isSender: isSender)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }
}
