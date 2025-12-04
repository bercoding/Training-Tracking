//
//  TodoItem.swift
//  Day2-Todolist
//
//  Created by GPT on 4/12/25.
//

import Foundation

struct TodoItem: Equatable, Identifiable {
    let id: String
    var content: String
    var isCompleted: Bool

    init(id: String = UUID().uuidString, content: String, isCompleted: Bool = false) {
        self.id = id
        self.content = content
        self.isCompleted = isCompleted
    }
}


