import Foundation
import UIKit
import FirebaseStorage

class FirebaseStorageService: StorageServiceProtocol {
    private let storage = Storage.storage()
    
    func uploadImage(image: UIImage, completion: @escaping (Result<URL, Error>) -> Void) {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            completion(.failure(NSError(domain: "StorageServiceError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed to convert image to data."])))
            return
        }
        
        let path = "images/\(UUID().uuidString).jpeg"
        let storageRef = storage.reference().child(path)
        
        storageRef.putData(imageData, metadata: nil) { metadata, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            storageRef.downloadURL { url, error in
                if let url = url {
                    completion(.success(url))
                } else {
                    completion(.failure(error ?? NSError(domain: "StorageServiceError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to get download URL."])))
                }
            }
        }
    }
    
    func uploadVideo(fileURL: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        let path = "videos/\(UUID().uuidString).mov"
        let storageRef = storage.reference().child(path)
        
        storageRef.putFile(from: fileURL, metadata: nil) { metadata, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            storageRef.downloadURL { url, error in
                if let url = url {
                    completion(.success(url))
                } else {
                    completion(.failure(error ?? NSError(domain: "StorageServiceError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to get download URL."])))
                }
            }
        }
    }
    
    func deleteFile(at url: URL, completion: @escaping (Result<Void, Error>) -> Void) {
        let storageRef = storage.reference(forURL: url.absoluteString)
        storageRef.delete { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
}
