//
//  OpenAIService.swift
//  IntelliChat
//
//  Created by Bayoumi on 10/06/2026.
//

import Foundation

class OpenAIService {
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1"
    
    init(apiKey: String) {
        self.apiKey = apiKey
    }
    
    /// Sends a flat array of DTO messages to the Chat completions endpoint
    func sendMessageFromHistory(model: String, messages: [OpenAIMessage]) async throws -> String {
        guard let url = URL(string: "\(baseURL)/chat/completions") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = OpenAIRequest(model: model, messages: messages)
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decodedResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)
        return decodedResponse.choices.first?.message.content ?? "No response received."
    }
    
    /// Sends a prompt string to the Image generations endpoint
    func generateImage(model: String, prompt: String) async throws -> String {
        guard let url = URL(string: "\(baseURL)/images/generations") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = OpenAIImageRequest(model: model, prompt: prompt, n: 1, size: "1024x1024")
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decodedResponse = try JSONDecoder().decode(OpenAIImageResponse.self, from: data)
        if let imageUrl = decodedResponse.data.first?.url {
            return imageUrl
        } else {
            throw NSError(domain: "ImageValue", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to parse image URL response."])
        }
    }
}
