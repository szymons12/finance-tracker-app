//
//  BudgetService.swift
//  Projekt-POIG
//
//  Created by Szymon on 19/06/2026.
//

import Foundation

class BudgetService {
    static let shared = BudgetService()
    private init() {}
    
    func createBudget(categoryId: UUID, limitAmount: Double, currency: String, month: String) async throws -> BudgetResponse {
        guard let url = URL(string: "\(Constants.baseUrl)/Budgets") else {
            throw URLError(.badURL)
        }
        let body = BudgetRequest(categoryId: categoryId, limitAmount: limitAmount, currency: currency, month: month)
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(body)
        
        if let token = KeychainManager.shared.getToken() {
             urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
         }
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        print("Odpowiedź serwera:", String(data: data, encoding: .utf8) ?? "brak")
        
        if let httpResponse = response as? HTTPURLResponse {
            print("Status code:", httpResponse.statusCode)
        }
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(BudgetResponse.self, from: data)
    }
}
