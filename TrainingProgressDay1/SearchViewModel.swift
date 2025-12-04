//
//  SearchViewModel.swift
//  TrainingProgressDay1
//

import Foundation
import RxSwift
import RxCocoa

final class SearchViewModel {

    struct Input {
        let searchText: Observable<String>
    }

    struct Output {
        let searchResultText: Driver<String>
    }

    private let disposeBag = DisposeBag()

    func transform(input: Input) -> Output {
        let searchResultText = processSearch(searchText: input.searchText)

        return Output(
            searchResultText: searchResultText
        )
    }

    // MARK: - Search Processing Logic

    private func processSearch(searchText: Observable<String>) -> Driver<String> {
        return searchText
            .debounce(.milliseconds(300), scheduler: MainScheduler.instance)
            .distinctUntilChanged()
            .flatMapLatest { [weak self] text -> Observable<String> in
                guard let self = self else { return .just("") }
                return self.callSearchAPI(keyword: text)
            }
            .startWith("Nhập từ khóa để search…")
            .asDriver(onErrorJustReturn: "Có lỗi xảy ra khi search")
    }

    // MARK: - Fake API Call

    private func callSearchAPI(keyword: String) -> Observable<String> {
        if keyword.isEmpty {
            return .just("Nhập từ khóa để search…")
        }

        return Observable.just("Kết quả cho '\(keyword)'")
            .delay(.milliseconds(500), scheduler: MainScheduler.instance)
    }
}
