import Foundation
import RxSwift

class APIService {
    func fetchTime(input: String) -> Observable<String> {
        return Observable.create { observer in
            DispatchQueue.global().asyncAfter(deadline: .now() + 1.0) {
                if input.lowercased() == "fail" {
                    observer.onError(NetworkError.generalError)
                } else {
                    let result = "Input: \(input)"
                    observer.onNext(result)
                    observer.onCompleted()
                }
            }
            return Disposables.create()
        }
    }
}

enum NetworkError: Error, LocalizedError {
    case generalError
    var errorDescription: String? {
        return "Lỗi API: Không thể kết nối hoặc dữ liệu không hợp lệ."
    }
}
