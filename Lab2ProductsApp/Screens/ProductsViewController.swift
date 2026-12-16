import SwiftUI
import UIKit

final class ProductsViewController: UIViewController {

    private enum ScreenState {
        case loading
        case loaded
        case error(String)
    }

    private let storage = StorageService.shared
    private let networkService = NetworkService.shared

    private var allOrangeProducts: [Product] = []
    private var filteredOrangeProducts: [Product] = []
    private var greenProducts: [Product] = []

    private var isSortAscending: Bool
    private var loadTask: Task<Void, Never>?

    // MARK: - Top Bar UI

    private let topBarView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let profileButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "person.crop.circle"), for: .normal)
        button.tintColor = .systemBlue
        button.layer.cornerRadius = 8
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.systemGray3.cgColor
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let searchTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Поиск"
        textField.borderStyle = .roundedRect
        textField.clearButtonMode = .whileEditing
        textField.returnKeyType = .search
        textField.autocorrectionType = .no

        let icon = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        icon.tintColor = .secondaryLabel
        icon.contentMode = .scaleAspectFit
        let iconContainer = UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 20))
        icon.frame = CGRect(x: 8, y: 0, width: 18, height: 20)
        iconContainer.addSubview(icon)

        textField.leftView = iconContainer
        textField.leftViewMode = .always
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()

    private let sortButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .systemBlue
        button.layer.cornerRadius = 8
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.systemGray3.cgColor
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    // MARK: - State Views

    private let loadingStackView: UIStackView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.startAnimating()

        let label = UILabel()
        label.text = "Загрузка..."
        label.font = .systemFont(ofSize: 16)
        label.textColor = .secondaryLabel

        let stack = UIStackView(arrangedSubviews: [indicator, label])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.textColor = .systemRed
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Загрузить еще раз", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        return button
    }()

    private lazy var errorStackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [errorLabel, retryButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private lazy var collectionView: UICollectionView = {
        let collection = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        collection.backgroundColor = .systemBackground
        collection.keyboardDismissMode = .onDrag
        collection.dataSource = self
        collection.register(ProductCell.self, forCellWithReuseIdentifier: ProductCell.reuseIdentifier)
        collection.translatesAutoresizingMaskIntoConstraints = false
        return collection
    }()

    // MARK: - Init & Lifecycle

    init() {
        self.isSortAscending = StorageService.shared.isSortAscending
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        loadTask?.cancel()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.backButtonDisplayMode = .minimal
        setupUI()
        setupActions()
        updateSortButtonIcon()
        loadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = .systemBackground

        view.addSubview(topBarView)
        topBarView.addSubview(profileButton)
        topBarView.addSubview(searchTextField)
        topBarView.addSubview(sortButton)

        view.addSubview(collectionView)
        view.addSubview(loadingStackView)
        view.addSubview(errorStackView)

        NSLayoutConstraint.activate([
            topBarView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            topBarView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            topBarView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            topBarView.heightAnchor.constraint(equalToConstant: 40),

            profileButton.leadingAnchor.constraint(equalTo: topBarView.leadingAnchor),
            profileButton.centerYAnchor.constraint(equalTo: topBarView.centerYAnchor),
            profileButton.widthAnchor.constraint(equalToConstant: 40),
            profileButton.heightAnchor.constraint(equalToConstant: 40),

            sortButton.trailingAnchor.constraint(equalTo: topBarView.trailingAnchor),
            sortButton.centerYAnchor.constraint(equalTo: topBarView.centerYAnchor),
            sortButton.widthAnchor.constraint(equalToConstant: 40),
            sortButton.heightAnchor.constraint(equalToConstant: 40),

            searchTextField.leadingAnchor.constraint(equalTo: profileButton.trailingAnchor, constant: 12),
            searchTextField.trailingAnchor.constraint(equalTo: sortButton.leadingAnchor, constant: -12),
            searchTextField.centerYAnchor.constraint(equalTo: topBarView.centerYAnchor),
            searchTextField.heightAnchor.constraint(equalToConstant: 40),

            collectionView.topAnchor.constraint(equalTo: topBarView.bottomAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            loadingStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            errorStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 32),
            errorStackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -32),
            errorStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func setupActions() {
        profileButton.addTarget(self, action: #selector(profileTapped), for: .touchUpInside)
        sortButton.addTarget(self, action: #selector(sortTapped), for: .touchUpInside)
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)
        searchTextField.delegate = self
    }

    private func makeLayout() -> UICollectionViewCompositionalLayout {
        return UICollectionViewCompositionalLayout { sectionIndex, _ in
            if sectionIndex == 0 {
                // Оранжевая секция с горизонтальным скроллом
                let itemSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .fractionalHeight(1.0)
                )
                let item = NSCollectionLayoutItem(layoutSize: itemSize)

                let groupSize = NSCollectionLayoutSize(
                    widthDimension: .absolute(140),
                    heightDimension: .absolute(110)
                )
                let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])

                let section = NSCollectionLayoutSection(group: group)
                section.orthogonalScrollingBehavior = .continuous
                section.interGroupSpacing = 12
                section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 16, bottom: 20, trailing: 16)
                return section
            } else {
                // Зеленая секция (вертикальный список)
                let itemSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .fractionalHeight(1.0)
                )
                let item = NSCollectionLayoutItem(layoutSize: itemSize)

                let groupSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .absolute(76)
                )
                let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])

                let section = NSCollectionLayoutSection(group: group)
                section.interGroupSpacing = 12
                section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16)
                return section
            }
        }
    }

    // MARK: - State Management

    private func updateState(_ state: ScreenState) {
        switch state {
        case .loading:
            loadingStackView.isHidden = false
            errorStackView.isHidden = true
            collectionView.isHidden = true
            searchTextField.isHidden = true
            sortButton.isHidden = true

        case .loaded:
            loadingStackView.isHidden = true
            errorStackView.isHidden = true
            collectionView.isHidden = false
            searchTextField.isHidden = false
            sortButton.isHidden = false

        case .error(let message):
            loadingStackView.isHidden = true
            errorStackView.isHidden = false
            errorLabel.text = message
            collectionView.isHidden = true
            searchTextField.isHidden = true
            sortButton.isHidden = true
        }
    }

    // MARK: - Data Loading

    private func loadData() {
        loadTask?.cancel()
        updateState(.loading)

        loadTask = Task { [weak self] in
            guard let self else { return }

            do {
                async let firstRequest = networkService.fetchProducts(limit: 10, skip: 0)
                async let secondRequest = networkService.fetchProducts(limit: 15, skip: 10)
                let (orangeItems, greenItems) = try await (firstRequest, secondRequest)

                guard !Task.isCancelled else { return }

                self.allOrangeProducts = orangeItems
                self.greenProducts = greenItems
                self.applySearchFilter()
                self.applySort()
                self.collectionView.reloadData()
                self.updateState(.loaded)
            } catch {
                guard !Task.isCancelled else { return }
                self.updateState(.error("Ошибка загрузки: \(error.localizedDescription)"))
            }
        }
    }

    // MARK: - Filtering & Sorting

    private func applySearchFilter() {
        let query = searchTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if query.isEmpty {
            filteredOrangeProducts = allOrangeProducts
        } else {
            filteredOrangeProducts = allOrangeProducts.filter {
                $0.title.localizedCaseInsensitiveContains(query)
            }
        }
    }

    private func applySort() {
        greenProducts.sort { lhs, rhs in
            let comparison = lhs.title.localizedCaseInsensitiveCompare(rhs.title)
            return isSortAscending ? (comparison == .orderedAscending) : (comparison == .orderedDescending)
        }
    }

    private func updateSortButtonIcon() {
        let imageName = isSortAscending ? "arrow.up" : "arrow.down"
        sortButton.setImage(UIImage(systemName: imageName), for: .normal)
    }

    // MARK: - Actions

    @objc private func searchTextChanged() {
        applySearchFilter()
        collectionView.reloadSections(IndexSet(integer: 0))
    }

    @objc private func sortTapped() {
        isSortAscending.toggle()
        storage.isSortAscending = isSortAscending
        updateSortButtonIcon()
        applySort()
        collectionView.reloadSections(IndexSet(integer: 1))
    }

    @objc private func retryTapped() {
        loadData()
    }

    @objc private func profileTapped() {
        let viewModel = ProfileViewModel(storage: storage)
        let host = UIHostingController(rootView: ProfileView(viewModel: viewModel))
        host.title = "Профиль"

        let logoutItem = UIBarButtonItem(
            image: UIImage(systemName: "rectangle.portrait.and.arrow.right"),
            style: .plain,
            target: self,
            action: #selector(logoutFromProfileTapped)
        )
        logoutItem.tintColor = .systemBrown

        let resetItem = UIBarButtonItem(
            barButtonSystemItem: .trash,
            target: self,
            action: #selector(resetRegistrationTapped)
        )
        resetItem.tintColor = .systemRed

        host.navigationItem.leftItemsSupplementBackButton = true
        host.navigationItem.leftBarButtonItem = logoutItem
        host.navigationItem.rightBarButtonItem = resetItem

        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.pushViewController(host, animated: true)
    }

    @objc private func logoutFromProfileTapped() {
        loadTask?.cancel()
        // Выход без сброса локальных данных — переходим на экран входа
        SceneDelegate.setRootViewController(AuthViewController(mode: .login))
    }

    @objc private func resetRegistrationTapped() {
        let alert = UIAlertController(
            title: "Сбросить регистрацию?",
            message: "Все локальные данные (логин, пароль, профиль и настройки) будут удалены.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Сбросить", style: .destructive) { [weak self] _ in
            self?.loadTask?.cancel()
            self?.storage.clearAll()
            SceneDelegate.setRootViewController(AuthViewController(mode: .register))
        })
        (navigationController?.topViewController ?? self).present(alert, animated: true)
    }
}

// MARK: - UICollectionViewDataSource

extension ProductsViewController: UICollectionViewDataSource {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return section == 0 ? filteredOrangeProducts.count : greenProducts.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ProductCell.reuseIdentifier,
            for: indexPath
        ) as? ProductCell else {
            return UICollectionViewCell()
        }

        if indexPath.section == 0 {
            cell.configure(with: filteredOrangeProducts[indexPath.item], style: .orange)
        } else {
            cell.configure(with: greenProducts[indexPath.item], style: .green)
        }

        return cell
    }
}

// MARK: - UITextFieldDelegate

extension ProductsViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
