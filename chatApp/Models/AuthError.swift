
import Foundation
import FirebaseAuth
import FirebaseFirestore
import GoogleSignIn
import Combine

enum AuthError: Error {
    case noUserFound
    case userFetchError(Error)
    case firestoreSaveError(Error)
    case googleSignInFailed
    case appleSignInFailed
}
