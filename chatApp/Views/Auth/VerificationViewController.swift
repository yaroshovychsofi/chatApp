import UIKit
import Combine
import FirebaseAuth

class VerificationViewController: UIViewController {
    
    private let viewModel: AuthViewModel
    private let router: Router
    private var cancellables = Set<AnyCancellable>()
    
    private let instructionsLabel: UILabel = {
        let label = UILabel()
        label.text = "Будь ласка, перевірте свою пошту та підтвердіть адресу, перейшовши за посиланням у листі."
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let checkStatusButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Перевірити статус", for: .normal)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let resendEmailButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Надіслати повторно", for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemRed
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    init(viewModel: AuthViewModel, router: Router) {
        self.viewModel = viewModel
        self.router = router
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(stackView)
        
        stackView.addArrangedSubview(instructionsLabel)
        stackView.addArrangedSubview(checkStatusButton)
        stackView.addArrangedSubview(resendEmailButton)
        stackView.addArrangedSubview(statusLabel)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
        
        checkStatusButton.addTarget(self, action: #selector(didTapCheckStatus), for: .touchUpInside)
        resendEmailButton.addTarget(self, action: #selector(didTapResendEmail), for: .touchUpInside)
    }
    
    private func setupBindings() {
        viewModel.$currentUser
            .sink { [weak self] user in
                if let user = user, user.isEmailVerified {
                    self?.router.showMainTabBar()
                }
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .sink { [weak self] errorMessage in
                self?.statusLabel.text = errorMessage
            }
            .store(in: &cancellables)
    }
    
    @objc private func didTapCheckStatus() {
        Auth.auth().currentUser?.reload { [weak self] error in
            guard let self = self else { return }
            
            if let error = error {
                self.statusLabel.text = "Не вдалося оновити статус: \(error.localizedDescription)"
                return
            }
            self.viewModel.refreshCurrentUser()
        }
    }
    
    @objc private func didTapResendEmail() {
        viewModel.sendVerificationEmail()
        statusLabel.text = "Лист надіслано повторно. Будь ласка, перевірте пошту."
    }
}
