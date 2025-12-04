//
//  OTPAndLoadViewController.swift
//  TrainingProgressDay1
//

import UIKit
import RxSwift
import RxCocoa

final class OTPAndLoadViewController: UIViewController {

    // MARK: - UI Components

    private let otpTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "OTP Demo"
        label.font = .boldSystemFont(ofSize: 20)
        label.textAlignment = .center
        return label
    }()

    private let otpDescriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "Operators: throttle + share"
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()

    private let sendOTPButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Gửi OTP", for: .normal)
        btn.backgroundColor = .systemOrange
        btn.tintColor = .white
        btn.layer.cornerRadius = 8
        btn.contentEdgeInsets = .init(top: 12, left: 24, bottom: 12, right: 24)
        return btn
    }()

    private let otpExplanationLabel: UILabel = {
        let label = UILabel()
//        label.text = """
//         Giải thích:
//        • throttle(30s): Chỉ cho phép bấm 1 lần mỗi 30 giây
//        • share: Nhiều subscriber dùng chung 1 subscription
//        • Countdown timer: Đếm ngược từ 30s về 0
//        """
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    private let loadTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Load Data Demo"
        label.font = .boldSystemFont(ofSize: 20)
        label.textAlignment = .center
        return label
    }()

    private let loadDescriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "Operators: retry + catchError + share(replay: 1)"
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let loadButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Load Data", for: .normal)
        btn.backgroundColor = .systemGreen
        btn.tintColor = .white
        btn.layer.cornerRadius = 8
        btn.contentEdgeInsets = .init(top: 12, left: 24, bottom: 12, right: 24)
        return btn
    }()

    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let itemsLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textColor = .label
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .systemRed
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()

    private let loadExplanationLabel: UILabel = {
        let label = UILabel()
//        label.text = """
//        • retry(2): Tự động thử lại tối đa 2 lần nếu lỗi
//        • catchError: Bắt lỗi và trả về giá trị mặc định (không làm chết stream)
//        • share(replay: 1): Nhiều subscriber dùng chung + nhớ giá trị cuối cùng
//        • API có 50% tỷ lệ lỗi để demo retry
//        """
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    private let scrollView = UIScrollView()
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .fill
        return stack
    }()

    // MARK: - Rx Components

    private let viewModel = OTPAndLoadViewModel()
    private let disposeBag = DisposeBag()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
    }

    // MARK: - Setup UI

    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "OTP & Load Data"

        scrollView.alwaysBounceVertical = true

        view.addSubview(scrollView)
        scrollView.addSubview(stackView)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])

        stackView.addArrangedSubview(otpTitleLabel)
        stackView.addArrangedSubview(otpDescriptionLabel)
        stackView.addArrangedSubview(sendOTPButton)
        stackView.addArrangedSubview(otpExplanationLabel)

        let separator1 = UIView()
        separator1.backgroundColor = .systemGray4
        separator1.translatesAutoresizingMaskIntoConstraints = false
        separator1.heightAnchor.constraint(equalToConstant: 1).isActive = true
        stackView.addArrangedSubview(separator1)

        stackView.addArrangedSubview(loadTitleLabel)
        stackView.addArrangedSubview(loadDescriptionLabel)

        let loadButtonContainer = UIStackView(arrangedSubviews: [loadButton, loadingIndicator])
        loadButtonContainer.axis = .horizontal
        loadButtonContainer.spacing = 12
        loadButtonContainer.alignment = .center
        stackView.addArrangedSubview(loadButtonContainer)

        stackView.addArrangedSubview(itemsLabel)
        stackView.addArrangedSubview(errorLabel)
        stackView.addArrangedSubview(loadExplanationLabel)
    }

    // MARK: - Bind ViewModel

    private func bindViewModel() {
        let input = OTPAndLoadViewModel.Input(
            sendOTPTap: sendOTPButton.rx.tap.asObservable(),
            loadDataTap: loadButton.rx.tap.asObservable()
        )

        let output = viewModel.transform(input: input)

        output.isSendOTPEnabled
            .drive(sendOTPButton.rx.isEnabled)
            .disposed(by: disposeBag)

        output.otpCountdownText
            .drive(sendOTPButton.rx.title())
            .disposed(by: disposeBag)

        output.itemsText
            .drive(itemsLabel.rx.text)
            .disposed(by: disposeBag)

        output.errorMessage
            .drive(errorLabel.rx.text)
            .disposed(by: disposeBag)

        output.isLoading
            .drive(loadingIndicator.rx.isAnimating)
            .disposed(by: disposeBag)
    }
}
