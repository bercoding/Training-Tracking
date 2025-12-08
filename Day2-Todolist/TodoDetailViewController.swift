//
//  TodoDetailViewController.swift
//  Day2-Todolist
//
//  Màn hình chi tiết của một Todo item
//

import UIKit
import ReactorKit
import RxSwift
import RxCocoa

final class TodoDetailViewController: UIViewController {
    
    // MARK: - UI
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let titleLabel = UILabel()
    private let contentTextView = UITextView()
    private let completedSwitch = UISwitch()
    private let completedLabel = UILabel()
    private let saveButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)
    
    // MARK: - Properties
    
    var disposeBag = DisposeBag()
    var reactor: TodoDetailReactor!
    var router: Router!
    
    private let todoId: String
    
    // MARK: - Init
    
    init(todoId: String) {
        self.todoId = todoId
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Life Cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLayout()
        setupRouter()
        setupReactor()
        bind(reactor: reactor)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Load data khi view xuất hiện
        reactor.action.onNext(.load)
    }
    
    // MARK: - Setup
    
    private func setupRouter() {
        router = TodoRouter(navigationController: navigationController)
    }
    
    private func setupReactor() {
        let container = DIContainer.shared
        let service = container.resolve(TodoServiceType.self)
        self.reactor = TodoDetailReactor(todoId: todoId, service: service)
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Chi Tiết Task"
        
        // Title Label
        titleLabel.text = "Nội dung:"
        titleLabel.font = .boldSystemFont(ofSize: 16)
        
        // Content TextView
        contentTextView.font = .systemFont(ofSize: 16)
        contentTextView.layer.borderColor = UIColor.systemGray4.cgColor
        contentTextView.layer.borderWidth = 1
        contentTextView.layer.cornerRadius = 8
        contentTextView.textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 8)
        
        // Completed Switch
        completedLabel.text = "Hoàn thành:"
        completedLabel.font = .systemFont(ofSize: 16)
        
        // Save Button
        saveButton.setTitle("Lưu", for: .normal)
        saveButton.backgroundColor = .systemBlue
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 8
        
        // Delete Button
        deleteButton.setTitle("Xóa", for: .normal)
        deleteButton.backgroundColor = .systemRed
        deleteButton.setTitleColor(.white, for: .normal)
        deleteButton.layer.cornerRadius = 8
        
        // Add subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(contentTextView)
        contentView.addSubview(completedLabel)
        contentView.addSubview(completedSwitch)
        contentView.addSubview(saveButton)
        contentView.addSubview(deleteButton)
        
        // Auto Layout
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentTextView.translatesAutoresizingMaskIntoConstraints = false
        completedLabel.translatesAutoresizingMaskIntoConstraints = false
        completedSwitch.translatesAutoresizingMaskIntoConstraints = false
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupLayout() {
        let guide = view.safeAreaLayoutGuide
        
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: guide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Title Label
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Content TextView
            contentTextView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            contentTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contentTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            contentTextView.heightAnchor.constraint(equalToConstant: 200),
            
            // Completed Label
            completedLabel.topAnchor.constraint(equalTo: contentTextView.bottomAnchor, constant: 24),
            completedLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            // Completed Switch
            completedSwitch.centerYAnchor.constraint(equalTo: completedLabel.centerYAnchor),
            completedSwitch.leadingAnchor.constraint(equalTo: completedLabel.trailingAnchor, constant: 12),
            
            // Save Button
            saveButton.topAnchor.constraint(equalTo: completedLabel.bottomAnchor, constant: 32),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Delete Button
            deleteButton.topAnchor.constraint(equalTo: saveButton.bottomAnchor, constant: 16),
            deleteButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            deleteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            deleteButton.heightAnchor.constraint(equalToConstant: 50),
            deleteButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    // MARK: - Binding
    
    func bind(reactor: TodoDetailReactor) {
        
        // Binding: State → UI
        reactor.state
            .map { $0.content }
            .distinctUntilChanged()
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] content in
                self?.contentTextView.text = content
            })
            .disposed(by: disposeBag)
        
        reactor.state
            .map { $0.isCompleted }
            .distinctUntilChanged()
            .bind(to: completedSwitch.rx.isOn)
            .disposed(by: disposeBag)
        
        // Binding: UI → Action
        completedSwitch.rx.isOn
            .skip(1) // Skip initial value
            .map { TodoDetailReactor.Action.toggleCompleted($0) }
            .bind(to: reactor.action)
            .disposed(by: disposeBag)
        
        saveButton.rx.tap
            .map { [weak self] _ in
                self?.contentTextView.text ?? ""
            }
            .map { TodoDetailReactor.Action.save($0) }
            .bind(to: reactor.action)
            .disposed(by: disposeBag)
        
        deleteButton.rx.tap
            .map { TodoDetailReactor.Action.delete }
            .bind(to: reactor.action)
            .disposed(by: disposeBag)
        
        // Navigate back sau khi delete
        reactor.state
            .map { $0.shouldDismiss }
            .distinctUntilChanged()
            .filter { $0 }
            .subscribe(onNext: { [weak self] _ in
                self?.navigationController?.popViewController(animated: true)
            })
            .disposed(by: disposeBag)
    }
}

