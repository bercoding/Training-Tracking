//
//  CounterReactor.swift
//  Day2-CounterApp
//
//  Created by Le Thanh Nhan on 4/12/25.
//

import ReactorKit


final class CounterReactor: Reactor {
    
    // MARK: - Action
    enum Action {
        case increment
        case decrement
        case reset
    }
    
    // MARK: - Mutation
    enum Mutation {
        case increaseValue      // Tăng giá trị
        case decreaseValue      // Giảm giá trị
        case resetValue         // Reset giá trị về 0
    }
    
    // MARK: - State
    struct State {
        var count: Int = 0          
        var isDecrementEnabled: Bool = false
    }
    
    // MARK: - Properties
    let initialState: State
    
    // MARK: - Initialization
    init() {
        self.initialState = State()
    }
    
    // MARK: - Mutate
    /// Mutate: Chuyển đổi Action thành Mutation
    /// Đây là nơi xử lý logic business và có thể gọi API, validation, etc.
    func mutate(action: Action) -> Observable<Mutation> {
        switch action {
        case .increment:
            return Observable.just(.increaseValue)
            
        case .decrement:
            return Observable.just(.decreaseValue)
            
        case .reset:
            return Observable.just(.resetValue)
        }
    }
    
    // MARK: - Reduce
    /// Reduce: Chuyển đổi State cũ + Mutation thành State mới
    /// Đây là pure function - không có side effects
    func reduce(state: State, mutation: Mutation) -> State {
        var newState = state
        
        switch mutation {
        case .increaseValue:
            newState.count += 1
            newState.isDecrementEnabled = newState.count > 0
            
        case .decreaseValue:
            newState.count -= 1
            newState.isDecrementEnabled = newState.count > 0
            
        case .resetValue:
            newState.count = 0
            newState.isDecrementEnabled = false
        }
        
        return newState
    }
}

