//
//  CounterViewController.swift
//  Day2-CounterApp
//
//  Created by Le Thanh Nhan on 4/12/25.
//

import UIKit
import ReactorKit
import RxSwift
import RxCocoa

/// CounterViewController - View hiển thị Counter
/// Tuân theo View Protocol từ ReactorKit
final class CounterViewController: UIViewController, View {
    
    // MARK: - Properties
    var disposeBag = DisposeBag()
    
    // MARK: - UI Components
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Counter App"
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let countLabel: UILabel = {
        let label = UILabel()
        label.text = "0"
        label.font = .systemFont(ofSize: 72, weight: .bold)
        label.textAlignment = .center
        label.textColor = .systemBlue
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let incrementButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("+", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 48, weight: .bold)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 50
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let decrementButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("-", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 48, weight: .bold)
        button.backgroundColor = .systemRed
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 50
        button.isEnabled = false
        button.alpha = 0.5
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let resetButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Reset", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 20, weight: .semibold)
        button.backgroundColor = .systemGray
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 25
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .equalSpacing
        stack.alignment = .center
        stack.spacing = 40
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Add subviews
        view.addSubview(titleLabel)
        view.addSubview(countLabel)
        view.addSubview(stackView)
        view.addSubview(resetButton)
        
        stackView.addArrangedSubview(decrementButton)
        stackView.addArrangedSubview(incrementButton)
        
        // Layout constraints
        NSLayoutConstraint.activate([
            // Title Label
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Count Label
            countLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            countLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -80),
            
            // Stack View (Buttons)
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.topAnchor.constraint(equalTo: countLabel.bottomAnchor, constant: 60),
            
            // Buttons size
            incrementButton.widthAnchor.constraint(equalToConstant: 100),
            incrementButton.heightAnchor.constraint(equalToConstant: 100),
            decrementButton.widthAnchor.constraint(equalToConstant: 100),
            decrementButton.heightAnchor.constraint(equalToConstant: 100),
            
            // Reset Button
            resetButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            resetButton.topAnchor.constraint(equalTo: stackView.bottomAnchor, constant: 40),
            resetButton.widthAnchor.constraint(equalToConstant: 150),
            resetButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    func bind(reactor: CounterReactor) {
        // MARK: - Action Binding
        // Bind button taps thành Actions
        incrementButton.rx.tap
            .map { CounterReactor.Action.increment }
            .bind(to: reactor.action)
            .disposed(by: disposeBag)
        
        decrementButton.rx.tap
            .map { CounterReactor.Action.decrement }
            .bind(to: reactor.action)
            .disposed(by: disposeBag)
        
        resetButton.rx.tap
            .map { CounterReactor.Action.reset }
            .bind(to: reactor.action)
            .disposed(by: disposeBag)
        
        // MARK: - State Binding
        // Bind State từ Reactor vào UI
        reactor.state
            .map { String($0.count) }
            .bind(to: countLabel.rx.text)
            .disposed(by: disposeBag)
        
        reactor.state
            .map { $0.isDecrementEnabled }
            .subscribe(onNext: { [weak self] isEnabled in
                self?.decrementButton.isEnabled = isEnabled
                self?.decrementButton.alpha = isEnabled ? 1.0 : 0.5
            })
            .disposed(by: disposeBag)
    }
}

