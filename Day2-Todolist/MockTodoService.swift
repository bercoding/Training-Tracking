//
//  MockTodoService.swift
//  Day2-Todolist
//
//  Mock service dùng cho testing
//

import Foundation
import RxSwift

/// Mock service để test - trả về dữ liệu fake
final class MockTodoService: TodoServiceType {
    
    private var mockItems: [TodoItem] = [
        TodoItem(content: "Task 1", isCompleted: false),
        TodoItem(content: "Task 2", isCompleted: true),
        TodoItem(content: "Task 3", isCompleted: false)
    ]
    
    func fetchTodos() -> Single<[TodoItem]> {
        return Single.just(mockItems)
            .delay(.milliseconds(100), scheduler: MainScheduler.instance)
    }
    
    func addTodo(content: String) -> Single<TodoItem> {
        let item = TodoItem(content: content)
        mockItems.append(item)
        return Single.just(item)
            .delay(.milliseconds(50), scheduler: MainScheduler.instance)
    }
    
    func deleteTodo(id: String) -> Single<String> {
        mockItems.removeAll { $0.id == id }
        return Single.just(id)
            .delay(.milliseconds(50), scheduler: MainScheduler.instance)
    }
    
    func toggleTodo(id: String) -> Single<TodoItem> {
        guard let index = mockItems.firstIndex(where: { $0.id == id }) else {
            return Single.error(TodoServiceError.itemNotFound)
        }
        var item = mockItems[index]
        item.isCompleted.toggle()
        mockItems[index] = item
        return Single.just(item)
            .delay(.milliseconds(50), scheduler: MainScheduler.instance)
    }
    
    func editTodo(id: String, content: String) -> Single<TodoItem> {
        guard let index = mockItems.firstIndex(where: { $0.id == id }) else {
            return Single.error(TodoServiceError.itemNotFound)
        }
        var item = mockItems[index]
        item.content = content
        mockItems[index] = item
        return Single.just(item)
            .delay(.milliseconds(50), scheduler: MainScheduler.instance)
    }
}

