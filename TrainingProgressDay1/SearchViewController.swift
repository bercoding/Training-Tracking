//
//  SearchViewController.swift
//  TrainingProgressDay1
//

import UIKit
import RxSwift
import RxCocoa

final class SearchViewController: UIViewController {

    // MARK: - UI Components

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Search Demo"
        label.font = .boldSystemFont(ofSize: 20)
        label.textAlignment = .center
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "Operators: debounce + flatMapLatest + distinctUntilChanged"
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let searchTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Nhập từ khóa search..."
        tf.borderStyle = .roundedRect
        tf.autocorrectionType = .no
        tf.clearButtonMode = .whileEditing
        return tf
    }()

    private let searchResultLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textColor = .label
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()

    private let explanationLabel: UILabel = {
        let label = UILabel()
//        label.text = """
//        Giải thích:
//        • debounce(300ms): Chờ bạn ngừng gõ 300ms mới xử lý
//        • distinctUntilChanged: Chỉ xử lý khi text thay đổi
//        • flatMapLatest: Chỉ giữ kết quả search mới nhất
//        """
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .fill
        return stack
    }()

    // MARK: - Rx Components

    private let viewModel = SearchViewModel()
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
        title = "Search"

        view.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])

        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(descriptionLabel)
        stackView.addArrangedSubview(searchTextField)
        stackView.addArrangedSubview(searchResultLabel)
        stackView.addArrangedSubview(explanationLabel)
    }

    // MARK: - Bind ViewModel

    private func bindViewModel() {
        let input = SearchViewModel.Input(
            searchText: searchTextField.rx.text.orEmpty.asObservable()
        )

        let output = viewModel.transform(input: input)

        output.searchResultText
            .drive(searchResultLabel.rx.text)
            .disposed(by: disposeBag)
    }
}
