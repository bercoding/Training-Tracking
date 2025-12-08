//
//  ViewController.swift
//  Day2-Todolist
//
//  Created by Le Thanh Nhan on 4/12/25.
//

import UIKit
import ReactorKit
import RxSwift
import RxCocoa
import SnapKit


final class ViewController: UIViewController {

    // MARK: - UI

    // Header View
    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let statsView = UIView()
    private let totalCountLabel = UILabel()
    private let completedCountLabel = UILabel()
    
    // Input Section
    private let inputContainerView = UIView()
    private let inputTextField = UITextField()
    private let addButton = UIButton(type: .system)
    
    // Search Section
    private let searchBar = UISearchBar()
    
    // Filter Section
    private let filterStackView = UIStackView()
    private let allFilterButton = UIButton(type: .system)
    private let activeFilterButton = UIButton(type: .system)
    private let completedFilterButton = UIButton(type: .system)
    
    // Content
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let errorLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    
    // Constraints (để update sau) - SnapKit Constraint references
    // Note: Không cần lưu constraint reference nếu dùng remakeConstraints

    // MARK: - ReactorKit

    var disposeBag = DisposeBag()
    var reactor: TodolistReactor!
    
    // MARK: - Router
    
    var router: Router!

    // MARK: - Life cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLayout()

        // Setup Router (Navigation)
        setupRouter()
        
        // Inject reactor từ DI Container
        setupReactor()
        bind(reactor: reactor)
    }
    
    // MARK: - Dependency Injection
    
    private func setupRouter() {
        // Setup Router để quản lý navigation
        router = TodoRouter(navigationController: navigationController)
    }
    
    private func setupReactor() {
        let container = DIContainer.shared
        
        // Lấy service từ container (đã được đăng ký bởi TodoInstaller)
        let service = container.resolve(TodoServiceType.self)
        
        // Tạo reactor với service đã được inject
        self.reactor = TodolistReactor(service: service)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Load data khi view xuất hiện
        reactor.action.onNext(.load)
    }

    // MARK: - Setup UI

    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "ReactorKit Todo"
        
        // Header View
        headerView.backgroundColor = .systemBlue.withAlphaComponent(0.1)
        titleLabel.text = "Todo List"
        titleLabel.font = .boldSystemFont(ofSize: 24)
        titleLabel.textAlignment = .center
        
        // Stats View
        statsView.backgroundColor = .systemGray6
        statsView.layer.cornerRadius = 12
        totalCountLabel.font = .systemFont(ofSize: 14)
        totalCountLabel.textColor = .systemGray
        totalCountLabel.text = "Tổng: 0"
        completedCountLabel.font = .systemFont(ofSize: 14)
        completedCountLabel.textColor = .systemGreen
        completedCountLabel.text = "Hoàn thành: 0"
        
        // Input Container
        inputContainerView.backgroundColor = .systemBackground
        inputTextField.placeholder = "Nhập công việc..."
        inputTextField.borderStyle = .roundedRect
        inputTextField.layer.borderColor = UIColor.systemBlue.cgColor
        inputTextField.layer.borderWidth = 1
        inputTextField.layer.cornerRadius = 8
        
        addButton.setTitle("Thêm", for: .normal)
        addButton.backgroundColor = .systemBlue
        addButton.setTitleColor(.white, for: .normal)
        addButton.layer.cornerRadius = 8
        
        // Search Bar
        searchBar.placeholder = "Tìm kiếm..."
        searchBar.searchBarStyle = .minimal
        
        // Filter Stack View
        filterStackView.axis = .horizontal
        filterStackView.distribution = .fillEqually
        filterStackView.spacing = 8
        
        allFilterButton.setTitle("Tất cả", for: .normal)
        allFilterButton.backgroundColor = .systemBlue
        allFilterButton.setTitleColor(.white, for: .normal)
        allFilterButton.layer.cornerRadius = 8
        
        activeFilterButton.setTitle("Chưa xong", for: .normal)
        activeFilterButton.backgroundColor = .systemGray5
        activeFilterButton.setTitleColor(.label, for: .normal)
        activeFilterButton.layer.cornerRadius = 8
        
        completedFilterButton.setTitle("Đã xong", for: .normal)
        completedFilterButton.backgroundColor = .systemGray5
        completedFilterButton.setTitleColor(.label, for: .normal)
        completedFilterButton.layer.cornerRadius = 8
        
        // Error Label
        errorLabel.textColor = .systemRed
        errorLabel.font = .systemFont(ofSize: 13)
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
        errorLabel.backgroundColor = .systemRed.withAlphaComponent(0.1)
        errorLabel.layer.cornerRadius = 8
        errorLabel.textAlignment = .center
        
        // Table View
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.separatorStyle = .singleLine
        tableView.backgroundColor = .systemBackground
        
        // Activity Indicator
        activityIndicator.hidesWhenStopped = true
        activityIndicator.style = .large
        activityIndicator.color = .systemBlue
        
        // Add subviews
        view.addSubview(headerView)
        headerView.addSubview(titleLabel)
        headerView.addSubview(statsView)
        statsView.addSubview(totalCountLabel)
        statsView.addSubview(completedCountLabel)
        
        view.addSubview(inputContainerView)
        inputContainerView.addSubview(inputTextField)
        inputContainerView.addSubview(addButton)
        
        view.addSubview(searchBar)
        view.addSubview(filterStackView)
        filterStackView.addArrangedSubview(allFilterButton)
        filterStackView.addArrangedSubview(activeFilterButton)
        filterStackView.addArrangedSubview(completedFilterButton)
        
        view.addSubview(errorLabel)
        view.addSubview(tableView)
        view.addSubview(activityIndicator)
    }

    private func setupLayout() {
        // Header View - sử dụng makeConstraints
        headerView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(120)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        statsView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().offset(-12)
            make.height.equalTo(40)
        }
        
        totalCountLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
        }
        
        completedCountLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
        }
        
        // Input Container - sử dụng makeConstraints với priority
        inputContainerView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(searchBar.snp.top)
            make.height.equalTo(70).priority(.high)  // Priority cao, nhưng có thể thay đổi
        }
        
        inputTextField.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalToSuperview().offset(12)
            make.bottom.equalToSuperview().offset(-12)
            make.trailing.equalTo(addButton.snp.leading).offset(-8)
        }
        
        addButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalTo(inputTextField)
            make.width.equalTo(80)
            make.height.equalTo(44)
        }
        
        // Search Bar
        searchBar.snp.makeConstraints { make in
            make.top.equalTo(inputContainerView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(56)
        }
        
        // Filter Stack View
        filterStackView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(40)
        }
        
        // Error Label
        errorLabel.snp.makeConstraints { make in
            make.top.equalTo(filterStackView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.greaterThanOrEqualTo(40).priority(.high)
        }
        
        // Table View - sử dụng makeConstraints với SafeArea
        tableView.snp.makeConstraints { make in
            make.top.equalTo(errorLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)  // SafeArea
        }
        
        // Activity Indicator
        activityIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
    // MARK: - Update Constraints (ví dụ khi cần thay đổi layout)
    
    private func updateLayoutForError(showError: Bool) {
        if showError {
            // remakeConstraints: Xóa constraints cũ và tạo mới
            errorLabel.snp.remakeConstraints { make in
                make.top.equalTo(filterStackView.snp.bottom).offset(8)
                make.leading.trailing.equalToSuperview().inset(16)
                make.height.greaterThanOrEqualTo(40)
            }
            
            // Remake constraint cho tableView
            tableView.snp.remakeConstraints { make in
                make.top.equalTo(errorLabel.snp.bottom).offset(8)
                make.leading.trailing.equalToSuperview()
                make.bottom.equalTo(view.safeAreaLayoutGuide)
            }
        } else {
            // remakeConstraints: Xóa constraints cũ và tạo mới với height = 0
            errorLabel.snp.remakeConstraints { make in
                make.top.equalTo(filterStackView.snp.bottom).offset(8)
                make.leading.trailing.equalToSuperview().inset(16)
                make.height.equalTo(0)  // Ẩn error label
            }
            
            // Remake constraint cho tableView
            tableView.snp.remakeConstraints { make in
                make.top.equalTo(filterStackView.snp.bottom).offset(8)  // Bỏ qua errorLabel
                make.leading.trailing.equalToSuperview()
                make.bottom.equalTo(view.safeAreaLayoutGuide)
            }
        }
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }

    // MARK: - ReactorKit Binding

    func bind(reactor: TodolistReactor) {
        // Action: thêm mới
        addButton.rx.tap
            .withLatestFrom(inputTextField.rx.text.orEmpty)
            .map { TodolistReactor.Action.add($0) }
            .bind(to: reactor.action)
            .disposed(by: disposeBag)

        // Clear textField sau khi số lượng item thay đổi (thường là sau khi thêm)
        reactor.state
            .map { $0.itemReactors.count }
            .distinctUntilChanged()
            .skip(1)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] _ in
                self?.inputTextField.text = ""
            })
            .disposed(by: disposeBag)

        // Binding danh sách itemReactors -> tableView
        reactor.state
            .map { $0.itemReactors }
            .distinctUntilChanged { lhs, rhs in
                lhs.map(\.currentState) == rhs.map(\.currentState)
            }
            .bind(to: tableView.rx.items(cellIdentifier: "Cell")) { [weak self] index, itemReactor, cell in
                let state = itemReactor.currentState
                cell.textLabel?.text = state.content
                cell.selectionStyle = .default
                
                // Thêm checkbox vào cell
                if cell.accessoryView == nil {
                    let checkbox = UIButton(type: .system)
                    checkbox.setImage(UIImage(systemName: "square"), for: .normal)
                    checkbox.setImage(UIImage(systemName: "checkmark.square.fill"), for: .selected)
                    checkbox.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
                    checkbox.tag = index
                    checkbox.addTarget(self, action: #selector(self?.checkboxTapped(_:)), for: .touchUpInside)
                    cell.accessoryView = checkbox
                }
                
                // Update checkbox state
                if let checkbox = cell.accessoryView as? UIButton {
                    checkbox.isSelected = state.isCompleted
                    checkbox.tag = index
                }
            }
            .disposed(by: disposeBag)
        
        // Action: Navigate to detail khi chọn cell
        tableView.rx.itemSelected
            .subscribe(onNext: { [weak self] indexPath in
                guard let self = self else { return }
                self.tableView.deselectRow(at: indexPath, animated: true)
                
                // Lấy todoId từ reactor
                if indexPath.row < self.reactor.currentState.itemReactors.count {
                    let itemReactor = self.reactor.currentState.itemReactors[indexPath.row]
                    let todoId = itemReactor.currentState.id
                    self.router.navigate(to: .detail(id: todoId))
                }
            })
            .disposed(by: disposeBag)

        // Action: xoá khi swipe to delete
        tableView.rx.itemDeleted
            .map { TodolistReactor.Action.delete($0) }
            .bind(to: reactor.action)
            .disposed(by: disposeBag)

        // State: loading
        reactor.state
            .map { $0.isLoading }
            .distinctUntilChanged()
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] isLoading in
                guard let self = self else { return }
                if isLoading {
                    self.activityIndicator.startAnimating()
                    self.view.isUserInteractionEnabled = false
                } else {
                    self.activityIndicator.stopAnimating()
                    self.view.isUserInteractionEnabled = true
                }
            })
            .disposed(by: disposeBag)

        // State: error handling - hiển thị message và update layout
        reactor.state
            .map { $0.error }
            .distinctUntilChanged { lhs, rhs in
                (lhs as NSError?)?.localizedDescription == (rhs as NSError?)?.localizedDescription
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] error in
                guard let self = self else { return }
                if let error = error {
                    self.errorLabel.text = error.localizedDescription
                    self.errorLabel.isHidden = false
                    self.updateLayoutForError(showError: true)
                } else {
                    self.errorLabel.text = nil
                    self.errorLabel.isHidden = true
                    self.updateLayoutForError(showError: false)
                }
            })
            .disposed(by: disposeBag)
        
        // State: Update stats (total count, completed count)
        reactor.state
            .map { $0.itemReactors }
            .distinctUntilChanged { lhs, rhs in
                lhs.map(\.currentState) == rhs.map(\.currentState)
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] itemReactors in
                guard let self = self else { return }
                let total = itemReactors.count
                let completed = itemReactors.filter { $0.currentState.isCompleted }.count
                
                self.totalCountLabel.text = "Tổng: \(total)"
                self.completedCountLabel.text = "Hoàn thành: \(completed)"
            })
            .disposed(by: disposeBag)
        
        // Filter buttons actions
        allFilterButton.rx.tap
            .subscribe(onNext: { [weak self] _ in
                self?.updateFilterButton(selected: .all)
            })
            .disposed(by: disposeBag)
        
        activeFilterButton.rx.tap
            .subscribe(onNext: { [weak self] _ in
                self?.updateFilterButton(selected: .active)
            })
            .disposed(by: disposeBag)
        
        completedFilterButton.rx.tap
            .subscribe(onNext: { [weak self] _ in
                self?.updateFilterButton(selected: .completed)
            })
            .disposed(by: disposeBag)
    }
    
    // MARK: - Actions
    
    @objc private func checkboxTapped(_ sender: UIButton) {
        let index = sender.tag
        guard index < reactor.currentState.itemReactors.count else { return }
        
        let indexPath = IndexPath(row: index, section: 0)
        reactor.action.onNext(.toggle(indexPath))
    }
    
    // MARK: - Helper Methods
    
    private enum FilterType {
        case all
        case active
        case completed
    }
    
    private func updateFilterButton(selected: FilterType) {
        // Reset all buttons
        allFilterButton.backgroundColor = .systemGray5
        allFilterButton.setTitleColor(.label, for: .normal)
        activeFilterButton.backgroundColor = .systemGray5
        activeFilterButton.setTitleColor(.label, for: .normal)
        completedFilterButton.backgroundColor = .systemGray5
        completedFilterButton.setTitleColor(.label, for: .normal)
        
        // Highlight selected button
        switch selected {
        case .all:
            allFilterButton.backgroundColor = .systemBlue
            allFilterButton.setTitleColor(.white, for: .normal)
        case .active:
            activeFilterButton.backgroundColor = .systemBlue
            activeFilterButton.setTitleColor(.white, for: .normal)
        case .completed:
            completedFilterButton.backgroundColor = .systemBlue
            completedFilterButton.setTitleColor(.white, for: .normal)
        }
        
        // TODO: Implement filter logic trong Reactor
        // reactor.action.onNext(.filter(selected))
    }
}


