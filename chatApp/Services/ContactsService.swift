import Contacts
import UIKit

class ContactsService: ContactsServiceProtocol {
    
    private let databaseService: DatabaseServiceProtocol
    private let store = CNContactStore()
    
    init(databaseService: DatabaseServiceProtocol) {
        self.databaseService = databaseService
    }
    
    func requestAccess(completion: @escaping (Result<Bool, Error>) -> Void) {
        store.requestAccess(for: .contacts) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(granted))
                }
            }
        }
    }
    
    func fetchContacts(completion: @escaping (Result<[CNContact], Error>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            var fetchedContacts: [CNContact] = []
            
            let keysToFetch = [
                CNContactGivenNameKey,
                CNContactFamilyNameKey,
                CNContactPhoneNumbersKey,
                CNContactEmailAddressesKey
            ] as [CNKeyDescriptor]
            
            let fetchRequest = CNContactFetchRequest(keysToFetch: keysToFetch)
            
            do {
                try self.store.enumerateContacts(with: fetchRequest) { (contact, stop) in
                    if !contact.phoneNumbers.isEmpty || !contact.emailAddresses.isEmpty {
                        fetchedContacts.append(contact)
                    }
                }
                
                DispatchQueue.main.async {
                    completion(.success(fetchedContacts))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }
}
