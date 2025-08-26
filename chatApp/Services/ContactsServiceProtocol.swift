
import Contacts

protocol ContactsServiceProtocol {
    func requestAccess(completion: @escaping (Result<Bool, Error>) -> Void)
    func fetchContacts(completion: @escaping (Result<[CNContact], Error>) -> Void)
}
