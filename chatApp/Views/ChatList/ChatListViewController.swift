import UIKit
import Combine
import FirebaseAuth

class ChatsListViewController: UIViewController {
    
    private let viewModel: ChatsListViewModel
    private let authViewModel: AuthViewModel
    private weak var router: Router?
    private var cancellables = Set<AnyCancellable>()
    
    private var userCache: [String: User] = [:]
    
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.register(ChatListCell.self, forCellReuseIdentifier: ChatListCell.reuseIdentifier)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.rowHeight = 70
        return tableView
    }()
    
    private lazy var searchController: UISearchController = {
        let sc = UISearchController(searchResultsController: nil)
        sc.searchResultsUpdater = self
        sc.obscuresBackgroundDuringPresentation = false
        sc.searchBar.placeholder = "Пошук чатів"
        sc.searchBar.searchBarStyle = .prominent
        return sc
    }()
    
    init(viewModel: ChatsListViewModel, authViewModel: AuthViewModel, router: Router) {
        self.viewModel = viewModel
        self.authViewModel = authViewModel
        self.router = router
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Чати"
        view.backgroundColor = .systemBackground
        setupUI()
        setupBindings()
        viewModel.fetchChats()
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
        view.addSubview(tableView)
        tableView.dataSource = self
        tableView.delegate = self
        
        navigationItem.searchController = searchController
        
        let newChatButton = UIBarButtonItem(
            image: UIImage(systemName: "square.and.pencil"),
            style: .plain,
            target: self,
            action: #selector(didTapNewChatButton)
        )
        
        let settingsButton = UIBarButtonItem(
            image: UIImage(systemName: "gearshape"),
            style: .plain,
            target: self,
            action: #selector(didTapSettingsButton)
        )
        
        let logoutButton = UIBarButtonItem(
            title: "Вийти",
            style: .plain,
            target: self,
            action: #selector(didTapLogoutButton)
        )
        
        navigationItem.rightBarButtonItems = [newChatButton, logoutButton]
        navigationItem.leftBarButtonItems = [settingsButton]
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    private func setupBindings() {
        viewModel.$chats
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
        
        authViewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                if let message = errorMessage {
                    self?.showErrorAlert(message: message)
                } else {
                    if FirebaseAuth.Auth.auth().currentUser == nil {
                        self?.router?.showLoginScreen()
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Помилка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    @objc private func didTapNewChatButton() {
        router?.showNewChatScreen()
    }
    
    @objc private func didTapSettingsButton() {
    }
    
    @objc private func didTapLogoutButton() {
        authViewModel.signOut()
    }
}

extension ChatsListViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.chats.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ChatListCell.reuseIdentifier, for: indexPath) as? ChatListCell else {
            return UITableViewCell()
        }
        
        let chat = viewModel.chats[indexPath.row]
        let currentUserID = Auth.auth().currentUser?.uid
        
        cell.configure(with: chat, userCache: userCache, currentUserID: currentUserID)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let selectedChat = viewModel.chats[indexPath.row]
        router?.showChatScreen(for: selectedChat)
    }
}

extension ChatsListViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let searchText = searchController.searchBar.text else { return }
        viewModel.searchChats(query: searchText)
    }
}
