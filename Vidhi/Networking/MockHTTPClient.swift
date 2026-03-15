//
//  MockHTTPClient.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation

enum MockError: Error {
    case fileNotFound(String)
}

/// Mock HTTP client that loads data from the main bundle
final class MockHTTPClient: HTTPClient {
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        // Simulate network delay for realistic behavior
        try await Task.sleep(for: .milliseconds(300))
        
        // Determine which mock file to load based on the request path
        let path = request.url?.path ?? ""
        let data = try loadMockData(for: path)
        
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: 200,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        
        return (data, response)
    }
    
    private func loadMockData(for path: String) throws -> Data {
        // For this implementation, we'll always return the recipes list
        // In a real scenario, you could differentiate between endpoints
        let fileName = "recipes"
        
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            throw MockError.fileNotFound(fileName)
        }
        
        return data
    }
}
