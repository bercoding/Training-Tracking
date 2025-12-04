//
//  LoginViewModel.swift
//  TrainingProgressDay1
//

import Foundation
import RxSwift
import RxCocoa

final class LoginViewModel {

    // MARK: - Input & Output

    struct Input {
        let emailText: Observable<String>
        let passwordText: Observable<String>
        let loginTap: Observable<Void>
    }

    struct Output {
        let isLoginButtonEnabled: Driver<Bool>
    }

    private let disposeBag = DisposeBag()

    // MARK: - Transform

    func transform(input: Input) -> Output {
        let isLoginEnabled = validateLoginForm(
            emailText: input.emailText,
            passwordText: input.passwordText
        )

        input.loginTap
            .withLatestFrom(isLoginEnabled.asObservable())
            .filter { $0 }
            .subscribe(onNext: { [weak self] _ in
                self?.performLogin()
            })
            .disposed(by: disposeBag)

        return Output(
            isLoginButtonEnabled: isLoginEnabled
        )
    }

    // MARK: - Form Validation Logic

    private func validateLoginForm(
        emailText: Observable<String>,
        passwordText: Observable<String>
    ) -> Driver<Bool> {
        return Observable
            .combineLatest(emailText, passwordText) { email, password -> Bool in
                let isEmailValid = !email.isEmpty && email.contains("@")
                let isPasswordValid = password.count >= 6
                return isEmailValid && isPasswordValid
            }
            .distinctUntilChanged()
            .asDriver(onErrorJustReturn: false)
    }

    // MARK: - Login Action

    private func performLogin() {
        print(" Login button tapped - Form hợp lệ!")
    }
}
