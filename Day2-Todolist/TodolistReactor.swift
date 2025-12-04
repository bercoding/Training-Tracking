//
//  TodolistReactor.swift
//  Day2-Todolist
//
//  Created by Le Thanh Nhan on 4/12/25.
//

import Foundation
import ReactorKit
import RxSwift

final class TodolistReactor: Reactor {

    // MARK: - Nested Types

    enum Action {
        case load                             // load danh sách ban đầu
        case add(String)                      // thêm item mới
        case delete(IndexPath)                // xoá item theo indexPath
        case toggle(IndexPath)                // toggle complete
        case edit(IndexPath, String)          // sửa content
        case clearError                       // xoá trạng thái lỗi
    }

    enum Mutation {
        case setLoading(Bool)
        case setItems([TodoItem])             // khi fetch từ service
        case appendItem(TodoItem)
        case updateItem(TodoItem)
        case removeItem(String)               // id
        case setError(Error?)
    }

    struct State {
        var itemReactors: [TodoItemReactor] = []  // Nested Reactors
        var isLoading: Bool = false
        var error: Error?
    }

    // MARK: - Properties

    let initialState: State = State()
    private let service: TodoServiceType

    // MARK: - Init (Service Injection)

    init(service: TodoServiceType = TodoService()) {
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
                    .map { Mutation.setItems($0) }
                    .catch { .just(.setError($0)) },
                .just(.setLoading(false))
            ])

        case .add(let content):
            let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {
                // ví dụ validation error
                return .just(.setError(TodoServiceError.unknown))
            }
            return Observable.concat([
                .just(.setLoading(true)),
                service.addTodo(content: trimmed)
                    .asObservable()
                    .map { Mutation.appendItem($0) }
                    .catch { .just(.setError($0)) },
                .just(.setLoading(false))
            ])

        case .delete(let indexPath):
            guard indexPath.row < currentState.itemReactors.count else { return .empty() }
            let reactor = currentState.itemReactors[indexPath.row]
            let id = reactor.currentState.id
            return Observable.concat([
                .just(.setLoading(true)),
                service.deleteTodo(id: id)
                    .asObservable()
                    .map { Mutation.removeItem($0) }
                    .catch { .just(.setError($0)) },
                .just(.setLoading(false))
            ])

        case .toggle(let indexPath):
            guard indexPath.row < currentState.itemReactors.count else { return .empty() }
            let reactor = currentState.itemReactors[indexPath.row]
            let id = reactor.currentState.id
            return Observable.concat([
                .just(.setLoading(true)),
                service.toggleTodo(id: id)
                    .asObservable()
                    .map { Mutation.updateItem($0) }
                    .catch { .just(.setError($0)) },
                .just(.setLoading(false))
            ])

        case .edit(let indexPath, let newText):
            guard indexPath.row < currentState.itemReactors.count else { return .empty() }
            let reactor = currentState.itemReactors[indexPath.row]
            let id = reactor.currentState.id
            return Observable.concat([
                .just(.setLoading(true)),
                service.editTodo(id: id, content: newText)
                    .asObservable()
                    .map { Mutation.updateItem($0) }
                    .catch { .just(.setError($0)) },
                .just(.setLoading(false))
            ])

        case .clearError:
            return .just(.setError(nil))
        }
    }

    func reduce(state: State, mutation: Mutation) -> State {
        var newState = state
        switch mutation {
        case .setLoading(let isLoading):
            newState.isLoading = isLoading

        case .setItems(let items):
            newState.itemReactors = items.map { TodoItemReactor(item: $0) }

        case .appendItem(let item):
            var reactors = newState.itemReactors
            reactors.append(TodoItemReactor(item: item))
            newState.itemReactors = reactors

        case .updateItem(let updatedItem):
            var reactors = newState.itemReactors
            if let index = reactors.firstIndex(where: { $0.currentState.id == updatedItem.id }) {
                reactors[index] = TodoItemReactor(item: updatedItem)
            }
            newState.itemReactors = reactors

        case .removeItem(let id):
            newState.itemReactors.removeAll { $0.currentState.id == id }

        case .setError(let error):
            newState.error = error
        }
        return newState
    }
}


