import UIKit
import FirebaseAuth
import Combine

class Router {
    
    private let window: UIWindow
    private let diContainer: DIContainer
    private var authCancellable: AnyCancellable?
    
    init(window: UIWindow, diContainer: DIContainer) {
        self.window = window
        self.diContainer = diContainer
        setupAuthListener()
    }
    
    func start() {
        if let user = Auth.auth().currentUser {
            if user.isEmailVerified {
                showMainTabBar()
            } else {
                showVerificationScreen()
            }
        } else {
            showLoginScreen()
        }
    }
    
    private func setupAuthListener() {
        self.authCancellable = diContainer.getAuthViewModel().$isLoggedIn
            .sink { [weak self] isLoggedIn in
                if !isLoggedIn {
                    self?.showLoginScreen()
                }
            }
    }
    
    func showLoginScreen() {
        let authService = diContainer.getAuthService()
        let viewModel = AuthViewModel(authService: authService, router: self)
        let loginVC = LoginViewController(viewModel: viewModel, router: self)
        
        window.rootViewController = loginVC
    }
    
    func showSignUpScreen() {
        let authService = diContainer.getAuthService()
        let viewModel = AuthViewModel(authService: authService, router: self)
        let signUpVC = SignUpViewController(viewModel: viewModel, router: self)
        
        window.rootViewController = signUpVC
    }
    
    func showVerificationScreen() {
        let authService = diContainer.getAuthService()
        let viewModel = AuthViewModel(authService: authService, router: self)
        let verificationVC = VerificationViewController(viewModel: viewModel, router: self)
        
        window.rootViewController = verificationVC
    }

    func showMainTabBar() {
        let tabBarController = UITabBarController()
        tabBarController.tabBar.backgroundColor = .systemGray6
        
        let chatsService = diContainer.getFirestoreDatabaseService()
        let chatsViewModel = ChatsListViewModel(databaseService: chatsService)
        let authViewModel = diContainer.getAuthViewModel()
        let chatsVC = ChatsListViewController(viewModel: chatsViewModel, authViewModel: authViewModel, router: self)
        let chatsNavController = UINavigationController(rootViewController: chatsVC)
        chatsNavController.tabBarItem = UITabBarItem(
            title: "Чати",
            image: UIImage(systemName: "message.fill"),
            tag: 0
        )
        
        let profileVC = UIViewController()
        profileVC.view.backgroundColor = .systemBackground
        profileVC.title = "Профіль"
        let profileNavController = UINavigationController(rootViewController: profileVC)
        profileNavController.tabBarItem = UITabBarItem(
            title: "Профіль",
            image: UIImage(systemName: "person.fill"),
            tag: 1
        )
        
        tabBarController.viewControllers = [chatsNavController, profileNavController]
        window.rootViewController = tabBarController
    }
    
    func showNewChatScreen() {
        let viewModel = diContainer.getNewChatViewModel()
        let newChatVC = NewChatViewController(viewModel: viewModel, router: self)
        
        if let navigationController = window.rootViewController?.children.first as? UINavigationController {
            navigationController.pushViewController(newChatVC, animated: true)
        } else if let tabBarController = window.rootViewController as? UITabBarController,
                  let navigationController = tabBarController.selectedViewController as? UINavigationController {
            navigationController.pushViewController(newChatVC, animated: true)
        }
    }
    
    func showChatScreen(for chat: Chat) {
        guard let chatViewModel = diContainer.getChatViewModel(chat: chat) else {
            print("Помилка: неможливо створити ChatViewModel.")
            return
        }
        
        let chatVC = ChatViewController(viewModel: chatViewModel, router: self)
        
        if let tabBarController = window.rootViewController as? UITabBarController,
           let navigationController = tabBarController.selectedViewController as? UINavigationController {
            navigationController.pushViewController(chatVC, animated: true)
        } else if let navigationController = window.rootViewController as? UINavigationController {
            navigationController.pushViewController(chatVC, animated: true)
        }
    }
}
