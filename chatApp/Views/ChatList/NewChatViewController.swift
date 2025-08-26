import UIKit
import Combine

class NewChatViewController: UIViewController {
    
    private let viewModel: NewChatViewModel
    private let router: Router
    private var cancellables = Set<AnyCancellable>()
    
    private lazy var searchController: UISearchController = {
        let sc = UISearchController(searchResultsController: nil)
        sc.searchResultsUpdater = self
        sc.obscuresBackgroundDuringPresentation = false
        sc.searchBar.placeholder = "Пошук за іменем, email або телефоном"
        return sc
    }()
    
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.register(UserCell.self, forCellReuseIdentifier: "UserCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    private lazy var createChatButton: UIBarButtonItem = {
        let button = UIBarButtonItem(title: "Створити", style: .done, target: self, action: #selector(didTapCreateChat))
        button.isEnabled = false
        return button
    }()
    
    init(viewModel: NewChatViewModel, router: Router) {
        self.viewModel = viewModel
        self.router = router
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Новий чат"
        view.backgroundColor = .systemBackground
        setupUI()
        setupBindings()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationItem.hidesSearchBarWhenScrolling = false
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationItem.hidesSearchBarWhenScrolling = true
    }
    
    private func setupUI() {
        navigationItem.searchController = searchController
        navigationItem.rightBarButtonItem = createChatButton
        
        view.addSubview(tableView)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.allowsMultipleSelection = true
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    private func setupBindings() {
        viewModel.$filteredContacts
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                if let message = errorMessage {
                    self?.showErrorAlert(message: message)
                }
            }
            .store(in: &cancellables)
        
        viewModel.$selectedUsers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] selectedUsers in
                self?.createChatButton.isEnabled = !selectedUsers.isEmpty
            }
            .store(in: &cancellables)
        
        viewModel.$chatCreatedSuccessfully
            .receive(on: DispatchQueue.main)
            .sink { [weak self] success in
                if success, let chat = self?.viewModel.existingChat {
                    self?.router.showChatScreen(for: chat)
                    self?.viewModel.resetState()
                }
            }
            .store(in: &cancellables)
    }
    
    @objc private func didTapCreateChat() {
        if viewModel.selectedUsers.count > 1 {
            showGroupNameAlert()
        } else {
            viewModel.createChat()
        }
    }
    
    private func showGroupNameAlert() {
        let alert = UIAlertController(title: "Назва групового чату", message: nil, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "Введіть назву"
        }
        alert.addAction(UIAlertAction(title: "Скасувати", style: .cancel))
        alert.addAction(UIAlertAction(title: "Створити", style: .default) { [weak self] _ in
            guard let groupName = alert.textFields?.first?.text, !groupName.isEmpty else { return }
            self?.viewModel.createNewChat(participants: self?.viewModel.selectedUsers.compactMap { $0.id } ?? [], name: groupName, isGroupChat: true)
        })
        present(alert, animated: true)
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Помилка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true)
    }
}

extension NewChatViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.filteredContacts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "UserCell", for: indexPath)
        let user = viewModel.filteredContacts[indexPath.row]
        cell.textLabel?.text = user.displayName
        
        if viewModel.selectedUsers.contains(where: { $0.id == user.id }) {
            cell.accessoryType = .checkmark
        } else {
            cell.accessoryType = .none
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let user = viewModel.filteredContacts[indexPath.row]
        if let index = viewModel.selectedUsers.firstIndex(where: { $0.id == user.id }) {
            viewModel.selectedUsers.remove(at: index)
        } else {
            viewModel.selectedUsers.append(user)
        }
        
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
}

extension NewChatViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        viewModel.searchText = searchController.searchBar.text ?? ""
    }
}
