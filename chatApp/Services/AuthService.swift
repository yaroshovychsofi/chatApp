import Foundation
import FirebaseAuth
import Combine

protocol AuthServiceProtocol: AnyObject {
    var currentUser: User? { get }
    var _currentUser: Published<User?>.Publisher { get }

    func signInWithEmail(email: String, password: String, completion: @escaping (Result<User, Error>) -> Void)
    func signUpWithEmail(email: String, password: String, displayName: String, completion: @escaping (Result<User, Error>) -> Void)

    func sendVerificationEmail(completion: @escaping (Result<Void, Error>) -> Void)

    func signInWithGoogle(completion: @escaping (Result<User, Error>) -> Void)

    func signOut() throws
}
