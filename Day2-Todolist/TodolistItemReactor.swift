import ReactorKit
import RxSwift

class TodoItemReactor: Reactor {
    // State của một mục công việc
    struct State: Equatable {
        var id: String
        var content: String
        var isCompleted: Bool
    }
    
    enum Action {
        case toggleCompleted // Chuyển đổi trạng thái hoàn thành
        case editContent(String) // Chỉnh sửa nội dung
    }
    
    enum Mutation {
        case setCompleted(Bool)
        case setContent(String)
    }
    
    let initialState: State
    
    init(item: TodoItem) { // Item Model ban đầu
        self.initialState = State(id: item.id, content: item.content, isCompleted: item.isCompleted)
    }

    func mutate(action: Action) -> Observable<Mutation> {
        switch action {
        case .toggleCompleted:
            // Đảo ngược trạng thái hiện tại
            let newStatus = !currentState.isCompleted
            return Observable.just(Mutation.setCompleted(newStatus))
            
        case .editContent(let newContent):
            return Observable.just(Mutation.setContent(newContent))
        }
    }
    
    func reduce(state: State, mutation: Mutation) -> State {
        var newState = state
        switch mutation {
        case .setCompleted(let completed):
            newState.isCompleted = completed
        case .setContent(let content):
            newState.content = content
        }
        return newState
    }
}
