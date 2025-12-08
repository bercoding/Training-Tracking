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
import SnapKit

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
    }
    
    private func setupLayout() {
        // ScrollView - sử dụng makeConstraints với SafeArea
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)  // SafeArea
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)  // SafeArea
        }
        
        // ContentView
        contentView.snp.makeConstraints { make in
            make.top.leading.trailing.bottom.equalToSuperview()
            make.width.equalTo(scrollView)  // Quan trọng cho ScrollView
        }
        
        // Title Label
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        
        // Content TextView - với priority
        contentTextView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(200).priority(.high)  // Priority cao
            make.height.greaterThanOrEqualTo(100).priority(.required)  // Minimum height
        }
        
        // Completed Label
        completedLabel.snp.makeConstraints { make in
            make.top.equalTo(contentTextView.snp.bottom).offset(24)
            make.leading.equalToSuperview().offset(16)
        }
        
        // Completed Switch
        completedSwitch.snp.makeConstraints { make in
            make.centerY.equalTo(completedLabel)
            make.leading.equalTo(completedLabel.snp.trailing).offset(12)
        }
        
        // Save Button
        saveButton.snp.makeConstraints { make in
            make.top.equalTo(completedLabel.snp.bottom).offset(32)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(50)
        }
        
        // Delete Button
        deleteButton.snp.makeConstraints { make in
            make.top.equalTo(saveButton.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(50)
            make.bottom.equalToSuperview().offset(-20)  // Bottom constraint cho ScrollView
        }
    }
    
    // MARK: - Update Constraints (ví dụ khi cần thay đổi layout)
    
    private func updateTextViewHeight(isExpanded: Bool) {
        // updateConstraints: Chỉ cập nhật constraints hiện có
        contentTextView.snp.updateConstraints { make in
            if isExpanded {
                make.height.equalTo(300).priority(.high)
            } else {
                make.height.equalTo(200).priority(.high)
            }
        }
        
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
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

