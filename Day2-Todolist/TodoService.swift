//
//  TodoService.swift
//  Day2-Todolist
//
//  Created by GPT on 4/12/25.
//

import Foundation
import RxSwift

/// Các error có thể xảy ra khi thao tác với TodoService
enum TodoServiceError: Error {
    case itemNotFound
    case unknown
}

/// Định nghĩa giao diện service (Service Injection)
protocol TodoServiceType {
    func fetchTodos() -> Single<[TodoItem]>
    func addTodo(content: String) -> Single<TodoItem>
    func deleteTodo(id: String) -> Single<String>
    func toggleTodo(id: String) -> Single<TodoItem>
    func editTodo(id: String, content: String) -> Single<TodoItem>
}

/// Implement in‑memory đơn giản, có thể thay thế bằng CoreData/API mà không đổi Reactor
final class TodoService: TodoServiceType {

    private var storage: [TodoItem] = []
    private let queue = DispatchQueue(label: "TodoService.queue", qos: .userInitiated)

    func fetchTodos() -> Single<[TodoItem]> {
        return Single<[TodoItem]>.create { [weak self] single in
            self?.queue.asyncAfter(deadline: .now() + 0.3) { // giả lập call async
                guard let self = self else { return }
                single(.success(self.storage))
            }
            return Disposables.create()
        }
    }

    func addTodo(content: String) -> Single<TodoItem> {
        return Single<TodoItem>.create { [weak self] single in
            self?.queue.asyncAfter(deadline: .now() + 0.2) {
                guard let self = self else { return }
                let item = TodoItem(content: content)
                self.storage.append(item)
                single(.success(item))
            }
            return Disposables.create()
        }
    }

    func deleteTodo(id: String) -> Single<String> {
        return Single<String>.create { [weak self] single in
            self?.queue.asyncAfter(deadline: .now() + 0.2) {
                guard let self = self else { return }
                if let index = self.storage.firstIndex(where: { $0.id == id }) {
                    self.storage.remove(at: index)
                    single(.success(id))
                } else {
                    single(.failure(TodoServiceError.itemNotFound))
                }
            }
            return Disposables.create()
        }
    }

    func toggleTodo(id: String) -> Single<TodoItem> {
        return Single<TodoItem>.create { [weak self] single in
            self?.queue.asyncAfter(deadline: .now() + 0.2) {
                guard let self = self else { return }
                guard let index = self.storage.firstIndex(where: { $0.id == id }) else {
                    single(.failure(TodoServiceError.itemNotFound))
                    return
                }
                var item = self.storage[index]
                item.isCompleted.toggle()
                self.storage[index] = item
                single(.success(item))
            }
            return Disposables.create()
        }
    }

    func editTodo(id: String, content: String) -> Single<TodoItem> {
        return Single<TodoItem>.create { [weak self] single in
            self?.queue.asyncAfter(deadline: .now() + 0.2) {
                guard let self = self else { return }
                guard let index = self.storage.firstIndex(where: { $0.id == id }) else {
                    single(.failure(TodoServiceError.itemNotFound))
                    return
                }
                var item = self.storage[index]
                item.content = content
                self.storage[index] = item
                single(.success(item))
            }
            return Disposables.create()
        }
    }
}


