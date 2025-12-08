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


final class ViewController: UIViewController {

    // MARK: - UI

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let inputTextField = UITextField()
    private let addButton = UIButton(type: .system)
    private let errorLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .medium)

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

        inputTextField.placeholder = "Nhập công việc..."
        inputTextField.borderStyle = .roundedRect

        addButton.setTitle("Thêm", for: .normal)

        errorLabel.textColor = .systemRed
        errorLabel.font = .systemFont(ofSize: 13)
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true

        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")

        activityIndicator.hidesWhenStopped = true

        view.addSubview(inputTextField)
        view.addSubview(addButton)
        view.addSubview(errorLabel)
        view.addSubview(tableView)
        view.addSubview(activityIndicator)

        inputTextField.translatesAutoresizingMaskIntoConstraints = false
        addButton.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupLayout() {
        let guide = view.safeAreaLayoutGuide

        NSLayoutConstraint.activate([
            inputTextField.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            inputTextField.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),

            addButton.leadingAnchor.constraint(equalTo: inputTextField.trailingAnchor, constant: 8),
            addButton.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            addButton.centerYAnchor.constraint(equalTo: inputTextField.centerYAnchor),
            addButton.widthAnchor.constraint(equalToConstant: 80),

            errorLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            errorLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16),
            errorLabel.topAnchor.constraint(equalTo: inputTextField.bottomAnchor, constant: 8),

            tableView.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: guide.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: guide.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: guide.centerYAnchor)
        ])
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

        // State: error handling - hiển thị message đơn giản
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
                } else {
                    self.errorLabel.text = nil
                    self.errorLabel.isHidden = true
                }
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
}


