//
//  TodoInstaller.swift
//  Day2-Todolist
//
//  Installer Pattern - Setup dependencies cho Todo feature
//

import Foundation

/// Protocol định nghĩa installer
protocol Installer {
    func install(container: DIContainer)
}

/// Installer cho Todo feature
/// Chịu trách nhiệm đăng ký tất cả dependencies liên quan đến Todo
final class TodoInstaller: Installer {
    
    func install(container: DIContainer) {
        // Đăng ký TodoService
        container.register({ TodoService() }, for: TodoServiceType.self)
        
        print("TodoInstaller: Đã đăng ký TodoService")
    }
}

