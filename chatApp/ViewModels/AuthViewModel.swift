import Foundation
import FirebaseAuth
import Combine

class AuthViewModel: ObservableObject {
    
    @Published var isLoggedIn = false
    @Published var currentUser: User?
    @Published var errorMessage: String?
    
    private let authService: any AuthServiceProtocol
    private weak var router: Router?
    private var cancellables = Set<AnyCancellable>()
    
    init(authService: any AuthServiceProtocol, router: Router?) {
        self.authService = authService
        self.router = router
        
        authService._currentUser
            .sink { [weak self] user in
                self?.currentUser = user
                self?.isLoggedIn = user != nil
                self?.errorMessage = nil
            }
            .store(in: &cancellables)
    }
    
    func signIn(email: String, password: String) {
        authService.signInWithEmail(email: email, password: password) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.router?.showMainTabBar()
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func signUp(email: String, password: String, displayName: String) {
        authService.signUpWithEmail(email: email, password: password, displayName: displayName) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.authService.sendVerificationEmail { _ in }
                    self?.router?.showVerificationScreen()
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func signOut() {
        do {
            try authService.signOut()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    func signInWithGoogle() {
        authService.signInWithGoogle { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.router?.showMainTabBar()
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func refreshCurrentUser() {
        if let firebaseUser = Auth.auth().currentUser {
            self.currentUser = User(
                id: firebaseUser.uid,
                email: firebaseUser.email ?? "",
                displayName: firebaseUser.displayName ?? "User",
                photoURL: firebaseUser.photoURL?.absoluteString,
                status: "Online",
                isOnline: true,
                lastSeen: Date(),
                fcmToken: nil,
                settings: UserSettings(theme: "light", notificationsEnabled: true, language: "en"),
                phoneNumber: firebaseUser.phoneNumber
            )
        } else {
            self.currentUser = nil
        }
    }
    
    func sendVerificationEmail() {
        authService.sendVerificationEmail { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    break
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
