//
//  LoadState.swift
//  RepsafeIOS
//
//  Created by SUPER CHARGE on 10/12/26.
//

import Foundation

/// A reusable enum to manage screen loading states inside ViewModels.
enum LoadState<Value: Equatable>: Equatable {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
    
    /// A helper property to quickly extract the underlying value if it is loaded.
    var value: Value? {
        if case .loaded(let val) = self {
            return val
        }
        return nil
    }
}
