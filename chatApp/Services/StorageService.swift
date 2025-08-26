
import Foundation
import UIKit

protocol StorageServiceProtocol {
    func uploadImage(image: UIImage, completion: @escaping (Result<URL, Error>) -> Void)
    func uploadVideo(fileURL: URL, completion: @escaping (Result<URL, Error>) -> Void)
    func deleteFile(at url: URL, completion: @escaping (Result<Void, Error>) -> Void)
}
