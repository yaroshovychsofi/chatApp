import UIKit
import Combine

class SignUpViewController: UIViewController {
    
    private let viewModel: AuthViewModel
    private let router: Router
    private var cancellables = Set<AnyCancellable>()
    
    private let emailTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Email"
        textField.borderStyle = .roundedRect
        textField.keyboardType = .emailAddress
        textField.autocapitalizationType = .none
        return textField
    }()
    
    private let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Password"
        textField.borderStyle = .roundedRect
        textField.isSecureTextEntry = true
        return textField
    }()
    
    private let displayNameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Display Name"
        textField.borderStyle = .roundedRect
        return textField
    }()
    
    private let signUpButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Sign Up", for: .normal)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        return button
    }()
    
    private let switchToLoginButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Already have an account? Log In", for: .normal)
        return button
    }()
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemRed
        label.textAlignment = .center
        label.numberOfLines = 0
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
        
        stackView.addArrangedSubview(emailTextField)
        stackView.addArrangedSubview(passwordTextField)
        stackView.addArrangedSubview(displayNameTextField)
        stackView.addArrangedSubview(signUpButton)
        stackView.addArrangedSubview(switchToLoginButton)
        stackView.addArrangedSubview(statusLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 50),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
        
        signUpButton.addTarget(self, action: #selector(didTapSignUp), for: .touchUpInside)
        switchToLoginButton.addTarget(self, action: #selector(didTapSwitchToLogin), for: .touchUpInside)
    }
    
    private func setupBindings() {
        viewModel.$errorMessage
            .sink { [weak self] errorMessage in
                self?.statusLabel.text = errorMessage
            }
            .store(in: &cancellables)
    }
    
    @objc private func didTapSignUp() {
        guard let email = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty,
              let displayName = displayNameTextField.text, !displayName.isEmpty else {
            statusLabel.text = "Будь ласка, заповніть усі поля для реєстрації."
            return
        }
        
        statusLabel.text = "Реєстрація..."
        viewModel.signUp(email: email, password: password, displayName: displayName)
    }
    
    @objc private func didTapSwitchToLogin() {
        router.showLoginScreen()
    }
}
