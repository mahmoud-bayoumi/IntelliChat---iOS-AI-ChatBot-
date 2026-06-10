//
//  ChatViewModel.swift
//  IntelliChat
//
//  Created by Bayoumi on 10/06/2026.
//

import Foundation
import SwiftUI
import SwiftData
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    @Published var currentSessionId: UUID?
    @Published var selectedModel: String = "gpt-4o-mini"
    @Published var inputMessage: String = ""
    @Published var isSending: Bool = false
    @Published var navigationPath = NavigationPath()
    
    let availableModels = ["gpt-4o-mini", "gpt-4o", "o3-mini", "dall-e-3", "gpt-image-2"]
    
    private let aiService: OpenAIService
    private var modelContext: ModelContext?
    
    init(apiKey: String) {
        self.aiService = OpenAIService(apiKey: apiKey)
    }
    
    func setupContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    func createNewSession(in context: ModelContext) {
        let newSession = ChatSession(title: "New Chat", model: selectedModel)
        context.insert(newSession)
        try? context.save()
        
        currentSessionId = newSession.id
        navigationPath.append(newSession)
    }
    
    func sendCurrentMessage(for session: ChatSession) async {
        guard !inputMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let context = modelContext else { return }
        
        let textToSend = inputMessage
        let activeModel = session.model
        inputMessage = ""
        isSending = true
        
        let userMessage = ChatMessage(role: .user, content: textToSend)
        session.messages.append(userMessage)
        
        if session.title == "New Chat" {
            let prefix = (activeModel.contains("dall-e") || activeModel.contains("image")) ? "" : ""
            session.title = prefix + String(textToSend.prefix(18)) + (textToSend.count > 18 ? "..." : "")
        }
        
        try? context.save()
        
        do {
            if activeModel.contains("dall-e") || activeModel.contains("image") {
                let imageUrl = try await aiService.generateImage(model: activeModel, prompt: textToSend)
                let aiMessage = ChatMessage(role: .assistant, content: imageUrl, isImage: true)
                session.messages.append(aiMessage)
            } else {
                let historyDTOs = session.messages.map { OpenAIMessage(role: $0.roleString, content: $0.content) }
                let reply = try await aiService.sendMessageFromHistory(model: activeModel, messages: historyDTOs)
                
                let aiMessage = ChatMessage(role: .assistant, content: reply)
                session.messages.append(aiMessage)
            }
            try? context.save()
        } catch {
            let errorMessage = ChatMessage(role: .system, content: "Error: \(error.localizedDescription)")
            session.messages.append(errorMessage)
            try? context.save()
        }
        
        isSending = false
    }
    
    func deleteSession(_ session: ChatSession, in context: ModelContext) {
        context.delete(session)
        try? context.save()
    }
}
