//
//  OTPAndLoadViewModel.swift
//  TrainingProgressDay1
//

import Foundation
import RxSwift
import RxCocoa

final class OTPAndLoadViewModel {

    // MARK: - Input & Output

    struct Input {
        let sendOTPTap: Observable<Void>
        let loadDataTap: Observable<Void>
    }

    struct Output {
        let isSendOTPEnabled: Driver<Bool>
        let otpCountdownText: Driver<String>
        let itemsText: Driver<String>
        let errorMessage: Driver<String>
        let isLoading: Driver<Bool>
    }

    private let disposeBag = DisposeBag()

    // MARK: - Transform

    func transform(input: Input) -> Output {
        let otpResult = processOTP(sendOTPTap: input.sendOTPTap)
        let loadResult = processLoadData(loadTap: input.loadDataTap)

        return Output(
            isSendOTPEnabled: otpResult.isButtonEnabled,
            otpCountdownText: otpResult.countdownText,
            itemsText: loadResult.itemsText,
            errorMessage: loadResult.errorMessage,
            isLoading: loadResult.isLoading
        )
    }

    // MARK: - OTP Processing Logic

    private func processOTP(sendOTPTap: Observable<Void>) -> (isButtonEnabled: Driver<Bool>, countdownText: Driver<String>) {
        let countdownSeconds = 30

        let countdownSubject = BehaviorSubject<Int>(value: 0)

        let tapShared = sendOTPTap
            .throttle(.seconds(countdownSeconds), scheduler: MainScheduler.instance)
            .share()

        tapShared
            .subscribe(onNext: { _ in
                countdownSubject.onNext(countdownSeconds)
                print("OTP sent! Countdown reset to \(countdownSeconds)s")
            })
            .disposed(by: disposeBag)

        Observable<Int>.interval(.seconds(1), scheduler: MainScheduler.instance)
            .withLatestFrom(countdownSubject) { (_, current) in max(current - 1, 0) }
            .bind(to: countdownSubject)
            .disposed(by: disposeBag)

        let isButtonEnabled = countdownSubject
            .map { $0 == 0 }
            .distinctUntilChanged()
            .asDriver(onErrorJustReturn: true)

        let countdownText = countdownSubject
            .map { seconds -> String in
                if seconds == 0 {
                    return "Gửi OTP"
                } else {
                    return "Gửi lại sau \(seconds)s"
                }
            }
            .asDriver(onErrorJustReturn: "Gửi OTP")

        return (isButtonEnabled: isButtonEnabled, countdownText: countdownText)
    }

    // MARK: - Load Data Processing Logic

    private func processLoadData(loadTap: Observable<Void>) -> (itemsText: Driver<String>, errorMessage: Driver<String>, isLoading: Driver<Bool>) {
        let activityIndicator = ActivityIndicator()
        let errorSubject = PublishSubject<String>()

        let loadResult = loadTap
            .flatMapLatest { [weak self] _ -> Observable<[String]> in
                guard let self = self else { return .just([]) }
                return self.callLoadAPI()
                    .trackActivity(activityIndicator)
                    .retry(2)
                    .catchError { error in
                        let errorMsg = "Load lỗi: \(error.localizedDescription)"
                        errorSubject.onNext(errorMsg)
                        print(" \(errorMsg)")
                        return .just([])
                    }
            }
            .share(replay: 1, scope: .forever)

        let itemsText = loadResult
            .map { items -> String in
                if items.isEmpty {
                    return "Không có dữ liệu"
                } else {
                    return items.joined(separator: ", ")
                }
            }
            .startWith("Chưa load dữ liệu")
            .asDriver(onErrorJustReturn: "Có lỗi xảy ra")

        let errorMessage = errorSubject
            .asDriver(onErrorJustReturn: "Có lỗi xảy ra")

        let isLoading = activityIndicator
            .asDriver()

        return (
            itemsText: itemsText,
            errorMessage: errorMessage,
            isLoading: isLoading
        )
    }

    // MARK: - Fake API Calls

    private func callLoadAPI() -> Observable<[String]> {
        let success = Bool.random()

        if success {
            print("API call thành công!")
            return Observable.just(["Item A", "Item B", "Item C"])
                .delay(.seconds(1), scheduler: MainScheduler.instance)
        } else {
            print("API call lỗi (để demo retry)")
            return Observable<[String]>.error(NSError(domain: "LoadAPI", code: -1, userInfo: [NSLocalizedDescriptionKey: "Random error để demo retry"]))
        }
    }
}
