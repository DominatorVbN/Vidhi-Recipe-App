//
//  HTTPClient.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation

/// Protocol abstraction over URLSession for testability and mocking
protocol HTTPClient: Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}
