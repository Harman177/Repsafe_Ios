//
//  LoadState.swift
//  RepsafeIOS
//
//  Created by SUPER CHARGE on 10/12/26.
//

import Foundation

/// A reusable enum to manage screen loading states inside ViewModels.
enum LoadState<Value> {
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
    
    var isLoading: Bool {
        if case .loading = self {return true}
            return false}
        
    var errorMessage: String?   {
        if case .failed(let message) = self {return message }
            return nil
        }
        
    }

extension LoadState: Equatable where Value: Equatable {}
extension LoadState: Sendable where Value: Sendable {}
