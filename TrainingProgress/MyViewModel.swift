import RxSwift
import RxCocoa

class MyViewModel {
    
    private let apiService: APIService
    
    let textInput = BehaviorRelay<String>(value: "")
    let fetchTap = PublishRelay<Void>()
    let resultText: Observable<String>
    let errorText: Observable<String>
    let isLoading: Observable<Bool>

    init(apiService: APIService = APIService()) {
        self.apiService = apiService
        
        let loadingSubject = BehaviorRelay<Bool>(value: false)
        
        let validInput = textInput
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        
        let apiResult = fetchTap
            .withLatestFrom(validInput)
            .flatMapLatest { inputString -> Observable<String> in
                loadingSubject.accept(true)
                return apiService.fetchTime(input: inputString)
                    .do(
                        onNext: { _ in loadingSubject.accept(false) },
                        onError: { _ in loadingSubject.accept(false) },
                        onCompleted: { loadingSubject.accept(false) }
                    )
            }
            .catchError { error -> Observable<String> in
                return Observable.just("Lỗi: \(error.localizedDescription)")
            }
            .share(replay: 1)
        
        self.resultText = apiResult
            .map { result in
                result.hasPrefix("Lỗi:") ? "" : result
            }
            .startWith("Bắt đầu nhập và nhấn Fetch")
        
        self.errorText = apiResult
            .map { result in
                result.hasPrefix("Lỗi:") ? result : ""
            }
        
        self.isLoading = loadingSubject.asObservable()
    }
}
