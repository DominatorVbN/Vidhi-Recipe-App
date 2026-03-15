//
//  URLSessionHTTPClient.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation

/// Production HTTP client using URLSession
final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await session.data(for: request)
    }
}
