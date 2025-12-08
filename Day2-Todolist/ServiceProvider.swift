//
//  ServiceProvider.swift
//  Day2-Todolist
//
//  Service Provider - Quản lý lifecycle của services
//

import Foundation

/// Service Provider quản lý lifecycle của services
/// - Singleton: Tạo 1 lần, dùng chung
/// - Factory: Tạo mới mỗi lần
/// - Scoped: Tạo mới theo scope (ví dụ: theo màn hình)
final class ServiceProvider {
    
    // MARK: - Singleton
    
    static let shared = ServiceProvider()
    
    // MARK: - Properties
    
    private var container = DIContainer.shared
    
    // MARK: - Init
    
    private init() {}
    
    // MARK: - Singleton Services
    
    /// TodoService dạng singleton (tạo 1 lần, dùng chung)
    lazy var todoService: TodoServiceType = {
        return container.resolve(TodoServiceType.self)
    }()
    
    // MARK: - Factory Services
    
    /// Tạo TodoService mới mỗi lần gọi (factory pattern)
    func createTodoService() -> TodoServiceType {
        return TodoService()
    }
    
    // MARK: - Scoped Services
    
    /// Dictionary lưu services theo scope
    private var scopedServices: [String: Any] = [:]
    
    /// Lấy service theo scope (cùng scope = cùng instance)
    /// - Parameters:
    ///   - type: Kiểu service
    ///   - scope: Scope name (ví dụ: "ViewController1", "ViewController2")
    /// - Returns: Service instance
    func getScopedService<T>(_ type: T.Type, scope: String) -> T {
        let key = "\(scope).\(String(describing: type))"
        
        // Nếu đã có trong scope, trả về instance cũ
        if let service = scopedServices[key] as? T {
            return service
        }
        
        // Tạo mới và lưu vào scope
        let service = container.resolve(type)
        scopedServices[key] = service
        return service
    }
    
    /// Xóa tất cả services trong một scope
    /// - Parameter scope: Scope name
    func clearScope(_ scope: String) {
        scopedServices = scopedServices.filter { !$0.key.hasPrefix("\(scope).") }
    }
    
    /// Xóa tất cả scoped services
    func clearAllScopes() {
        scopedServices.removeAll()
    }
}

