import Foundation
import FirebaseAuth
import FirebaseFirestore
import GoogleSignIn
import Combine
import Firebase

class FirebaseAuthService: NSObject, AuthServiceProtocol {
    
    @Published private(set) var _internalCurrentUser: User?
    private let databaseService: FirestoreDatabaseService
    
    var currentUser: User? {
        return _internalCurrentUser
    }
    
    var _currentUser: Published<User?>.Publisher {
        $_internalCurrentUser
    }
    
    private let firestore = Firestore.firestore()
    private var authStateDidChangeListenerHandle: AuthStateDidChangeListenerHandle?
    
    init(databaseService: FirestoreDatabaseService) {
        self.databaseService = databaseService
        super.init()
        setupAuthStateListener()
    }
    
    deinit {
        if let handle = authStateDidChangeListenerHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }
    
    private func setupAuthStateListener() {
        authStateDidChangeListenerHandle = Auth.auth().addStateDidChangeListener { [weak self] auth, user in
            guard let self = self else { return }
            
            if let firebaseUser = user {
                self.fetchUserFromFirestore(uid: firebaseUser.uid) { result in
                    switch result {
                    case .success(let appUser):
                        self._internalCurrentUser = appUser
                    case .failure:
                        self._internalCurrentUser = nil
                    }
                }
            } else {
                self._internalCurrentUser = nil
            }
        }
    }
    
    func signInWithEmail(email: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] authResult, error in
            guard let self = self else { return }
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let firebaseUser = authResult?.user else {
                completion(.failure(AuthError.noUserFound))
                return
            }
            
            self.fetchUserFromFirestore(uid: firebaseUser.uid, completion: completion)
        }
    }
    
    func signUpWithEmail(email: String, password: String, displayName: String, completion: @escaping (Result<User, Error>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] authResult, error in
            guard let self = self else { return }
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let firebaseUser = authResult?.user else {
                completion(.failure(AuthError.noUserFound))
                return
            }
            
            let newUser = User(
                id: firebaseUser.uid,
                email: email,
                displayName: displayName,
                photoURL: firebaseUser.photoURL?.absoluteString,
                status: "Online",
                isOnline: true,
                lastSeen: Date(),
                fcmToken: nil,
                settings: UserSettings(theme: "light", notificationsEnabled: true, language: "uk"),
                phoneNumber: firebaseUser.phoneNumber
            )
            
            self.saveUserToFirestore(user: newUser) { saveResult in
                switch saveResult {
                case .success:
                    completion(.success(newUser))
                case .failure(let saveError):
                    completion(.failure(saveError))
                }
            }
        }
    }
    
    func sendVerificationEmail(completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = Auth.auth().currentUser else {
            completion(.failure(AuthError.noUserFound))
            return
        }
        user.sendEmailVerification { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func signInWithGoogle(completion: @escaping (Result<User, Error>) -> Void) {
        guard let clientID = FirebaseApp.app()?.options.clientID,
              let rootViewController = UIApplication.shared.windows.first?.rootViewController else {
            completion(.failure(AuthError.googleSignInFailed))
            return
        }
        
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { [weak self] signInResult, error in
            guard let self = self else { return }
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let idToken = signInResult?.user.idToken?.tokenString else {
                completion(.failure(AuthError.googleSignInFailed))
                return
            }
            
            let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: signInResult?.user.accessToken.tokenString ?? "")
            
            Auth.auth().signIn(with: credential) { [weak self] authResult, error in
                guard let self = self else { return }
                
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let firebaseUser = authResult?.user else {
                    completion(.failure(AuthError.noUserFound))
                    return
                }
                
                self.handleSocialSignIn(with: firebaseUser, completion: completion)
            }
        }
    }
    
    func signOut() throws {
        try Auth.auth().signOut()
        GIDSignIn.sharedInstance.signOut()
    }
    
    private func handleSocialSignIn(with firebaseUser: FirebaseAuth.User, completion: @escaping (Result<User, Error>) -> Void) {
        let userRef = firestore.collection("users").document(firebaseUser.uid)
        
        userRef.getDocument { [weak self] document, error in
            guard let self = self else { return }
            
            if let document = document, document.exists {
                self.fetchUserFromFirestore(uid: firebaseUser.uid, completion: completion)
            } else {
                let newUser = User(
                    id: firebaseUser.uid,
                    email: firebaseUser.email ?? "",
                    displayName: firebaseUser.displayName ?? "New User",
                    photoURL: firebaseUser.photoURL?.absoluteString,
                    status: "Online",
                    isOnline: true,
                    lastSeen: Date(),
                    fcmToken: nil,
                    settings: UserSettings(theme: "light", notificationsEnabled: true, language: "en"),
                    phoneNumber: firebaseUser.phoneNumber
                )
                
                self.saveUserToFirestore(user: newUser) { saveResult in
                    switch saveResult {
                    case .success:
                        completion(.success(newUser))
                    case .failure(let saveError):
                        completion(.failure(saveError))
                    }
                }
            }
        }
    }
    
    private func fetchUserFromFirestore(uid: String, completion: @escaping (Result<User, Error>) -> Void) {
        databaseService.fetchUser(by: uid, completion: completion)
    }
    
    private func saveUserToFirestore(user: User, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let uid = user.id else {
            completion(.failure(AuthError.noUserFound))
            return
        }
        
        do {
            try firestore.collection("users").document(uid).setData(from: user) { error in
                if let error = error {
                    completion(.failure(AuthError.firestoreSaveError(error)))
                } else {
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
}
