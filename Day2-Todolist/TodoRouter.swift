//
//  TodoRouter.swift
//  Day2-Todolist
//
//  Router Pattern - Quản lý navigation/điều hướng
//

import UIKit

/// Định nghĩa các route có thể điều hướng đến
enum TodoRoute {
    case list                    // Màn hình danh sách
    case detail(id: String)      // Màn hình chi tiết
    case add                     // Màn hình thêm mới
    case edit(id: String)        // Màn hình chỉnh sửa
}

/// Protocol định nghĩa router
protocol Router {
    func navigate(to route: TodoRoute)
}

/// Router cho Todo feature
/// Chịu trách nhiệm điều hướng giữa các màn hình Todo
final class TodoRouter: Router {
    
    // MARK: - Properties
    
    weak var navigationController: UINavigationController?
    
    // MARK: - Init
    
    init(navigationController: UINavigationController?) {
        self.navigationController = navigationController
    }
    
    // MARK: - Navigation
    
    func navigate(to route: TodoRoute) {
        switch route {
        case .list:
            navigateToList()
            
        case .detail(let id):
            navigateToDetail(id: id)
            
        case .add:
            navigateToAdd()
            
        case .edit(let id):
            navigateToEdit(id: id)
        }
    }
    
    // MARK: - Private Navigation Methods
    
    private func navigateToList() {
        let container = DIContainer.shared
        let service = container.resolve(TodoServiceType.self)
        let reactor = TodolistReactor(service: service)
        let vc = ViewController()
        vc.reactor = reactor
        
        navigationController?.setViewControllers([vc], animated: true)
    }
    
    private func navigateToDetail(id: String) {
        let vc = TodoDetailViewController(todoId: id)
        navigationController?.pushViewController(vc, animated: true)
    }
    
    private func navigateToAdd() {
        // TODO: Implement khi có màn hình add
        print("Navigate to add")
        // let vc = AddTodoViewController()
        // navigationController?.present(vc, animated: true)
    }
    
    private func navigateToEdit(id: String) {
        // TODO: Implement khi có màn hình edit
        print("Navigate to edit: \(id)")
        // let vc = EditTodoViewController(id: id)
        // navigationController?.pushViewController(vc, animated: true)
    }
}

