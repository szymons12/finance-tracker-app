//
//  AuthService.swift
//  Projekt-POIG
//
//  Created by Szymon on 18/06/2026.
//

import Foundation
import Combine

class AuthService{
    
    static let shared = AuthService()
    private init() {}
    
    
    
    func login(email: String, password: String) async throws -> LoginResponse {
        guard let url = URL(string: "\(Constants.baseUrl)/Auth/login") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = LoginRequest(email: email, password: password)
        request.httpBody = try JSONEncoder().encode(body)
        
        let(data, response) = try await URLSession.shared.data(for: request)
        print("Odpowiedź serwera:", String(data: data, encoding: .utf8) ?? "brak")
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(LoginResponse.self, from: data)
    }
    
    func register(name: String, email: String, password: String) async throws -> RegisterResponse {
        guard let url = URL(string: "\(Constants.baseUrl)/Auth/register") else {
            throw URLError(.badURL)
        }
        
        let body = RegisterRequest(name: name, email: email, password: password)
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        print("Odpowiedź serwera:", String(data: data, encoding: .utf8) ?? "brak")
        
        if let httpResponse = response as? HTTPURLResponse {
            print("Status code:", httpResponse.statusCode)
        }
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(RegisterResponse.self, from: data)
    }
    
    
    
}
