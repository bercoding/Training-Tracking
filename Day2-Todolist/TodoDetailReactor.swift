//
//  TodoDetailReactor.swift
//  Day2-Todolist
//
//  Reactor cho màn hình chi tiết Todo
//

import Foundation
import ReactorKit
import RxSwift

final class TodoDetailReactor: Reactor {
    
    // MARK: - Action
    
    enum Action {
        case load
        case save(String)
        case toggleCompleted(Bool)
        case delete
    }
    
    // MARK: - Mutation
    
    enum Mutation {
        case setLoading(Bool)
        case setContent(String)
        case setCompleted(Bool)
        case setError(Error?)
        case setShouldDismiss(Bool)
    }
    
    // MARK: - State
    
    struct State {
        var content: String = ""
        var isCompleted: Bool = false
        var isLoading: Bool = false
        var error: Error?
        var shouldDismiss: Bool = false
    }
    
    // MARK: - Properties
    
    let initialState: State = State()
    private let todoId: String
    private let service: TodoServiceType
    
    // MARK: - Init
    
    init(todoId: String, service: TodoServiceType) {
        self.todoId = todoId
        self.service = service
    }
    
    // MARK: - Transform
    
    func mutate(action: Action) -> Observable<Mutation> {
        switch action {
        case .load:
            return Observable.concat([
                .just(.setLoading(true)),
                service.fetchTodos()
                    .asObservable()
                    .flatMap { todos -> Observable<Mutation> in
                        guard let todo = todos.first(where: { $0.id == self.todoId }) else {
                            return .just(.setError(TodoServiceError.itemNotFound))
                        }
                        return Observable.of(
                            .setContent(todo.content),
                            .setCompleted(todo.isCompleted)
                        )
                    }
                    .catch { .just(.setError($0)) },
                .just(.setLoading(false))
            ])
            
        case .save(let content):
            let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {
                return .just(.setError(TodoServiceError.unknown))
            }
            return Observable.concat([
                .just(.setLoading(true)),
                service.editTodo(id: todoId, content: trimmed)
                    .asObservable()
                    .map { Mutation.setContent($0.content) }
                    .catch { .just(.setError($0)) },
                .just(.setLoading(false))
            ])
            
        case .toggleCompleted(let isCompleted):
            return Observable.concat([
                .just(.setLoading(true)),
                service.toggleTodo(id: todoId)
                    .asObservable()
                    .map { Mutation.setCompleted($0.isCompleted) }
                    .catch { .just(.setError($0)) },
                .just(.setLoading(false))
            ])
            
        case .delete:
            return Observable.concat([
                .just(.setLoading(true)),
                service.deleteTodo(id: todoId)
                    .asObservable()
                    .map { _ in Mutation.setShouldDismiss(true) }
                    .catch { .just(.setError($0)) },
                .just(.setLoading(false))
            ])
        }
    }
    
    func reduce(state: State, mutation: Mutation) -> State {
        var newState = state
        switch mutation {
        case .setLoading(let isLoading):
            newState.isLoading = isLoading
        case .setContent(let content):
            newState.content = content
        case .setCompleted(let isCompleted):
            newState.isCompleted = isCompleted
        case .setError(let error):
            newState.error = error
        case .setShouldDismiss(let shouldDismiss):
            newState.shouldDismiss = shouldDismiss
        }
        return newState
    }
}

