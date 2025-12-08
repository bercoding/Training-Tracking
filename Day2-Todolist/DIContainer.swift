//
//  DIContainer.swift
//  Day2-Todolist
//
//  Dependency Injection Container đơn giản
//

import Foundation

/// DI Container quản lý dependencies của app
final class DIContainer {
    
    // MARK: - Singleton
    
    static let shared = DIContainer()
    
    // MARK: - Properties
    
    /// Dictionary lưu trữ các factory functions
    private var factories: [String: () -> Any] = [:]
    
    /// Flag để đảm bảo default services chỉ được setup 1 lần
    private var isDefaultServicesSetup = false
    
    // MARK: - Init
    
    private init() {
        // Private init để đảm bảo chỉ có 1 instance (Singleton)
    }
    
    // MARK: - Default Services
    
    /// Setup các services mặc định (lazy initialization)
    private func ensureDefaultServices() {
        guard !isDefaultServicesSetup else { return }
        isDefaultServicesSetup = true
        
        // Đăng ký TodoService mặc định
        register({ TodoService() }, for: TodoServiceType.self)
        
        print("Default services đã được đăng ký trong DIContainer")
    }
    
    // MARK: - Register
    
    /// Đăng ký một factory function để tạo service
    /// - Parameters:
    ///   - factory: Closure trả về instance của service
    ///   - type: Kiểu của service (protocol)
    func register<T>(_ factory: @escaping () -> T, for type: T.Type) {
        let key = String(describing: type)
        factories[key] = factory
    }
    
    // MARK: - Resolve
    
    /// Lấy instance của service từ container
    /// - Parameter type: Kiểu của service cần lấy
    /// - Returns: Instance của service
    func resolve<T>(_ type: T.Type) -> T {
        // Đảm bảo default services đã được setup
        ensureDefaultServices()
        
        let key = String(describing: type)
        
        // Debug: In ra tất cả services đã đăng ký
        if factories.isEmpty {
            print("DIContainer đang trống! Không có service nào được đăng ký.")
        } else {
            print("Services đã đăng ký: \(factories.keys.joined(separator: ", "))")
        }
        
        guard let factory = factories[key] else {
            print("Không tìm thấy service: \(key)")
            print("Danh sách services hiện có: \(factories.keys.joined(separator: ", "))")
            fatalError("Service chưa được đăng ký: \(key)\n" +
                      "Hãy gọi container.register() trước khi resolve")
        }
        
        // Gọi factory và cast result về type T
        let result = factory()
        
        guard let typedResult = result as? T else {
            fatalError("Không thể cast service \(key) về type \(T.self)")
        }
        
        print("Resolve thành công: \(key)")
        return typedResult
    }
    
    /// Xóa tất cả registered services (hữu ích khi test)
    func reset() {
        factories.removeAll()
        isDefaultServicesSetup = false
    }
}

