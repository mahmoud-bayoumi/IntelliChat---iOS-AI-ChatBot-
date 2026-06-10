//
//  ChatSession.swift
//  IntelliChat
//
//  Created by Bayoumi on 10/06/2026.
//

import Foundation
import SwiftData

@Model
final class ChatSession {
    @Attribute(.unique) var id: UUID
    var title: String
    var model: String
    var date: Date
    
    @Relationship(deleteRule: .cascade, inverse: \ChatMessage.session)
    var messages: [ChatMessage] = []
    
    init(id: UUID = UUID(), title: String, model: String, date: Date = Date()) {
        self.id = id
        self.title = title
        self.model = model
        self.date = date
    }
}

@Model
final class ChatMessage {
    @Attribute(.unique) var id: UUID
    var roleString: String
    var content: String
    var timestamp: Date
    var isImage: Bool
    
    // Back-reference back to parent container session
    var session: ChatSession?
    
    var role: MessageRole {
        get { MessageRole(rawValue: roleString) ?? .user }
        set { roleString = newValue.rawValue }
    }
    
    init(id: UUID = UUID(), role: MessageRole, content: String, timestamp: Date = Date(), isImage: Bool = false) {
        self.id = id
        self.roleString = role.rawValue
        self.content = content
        self.timestamp = timestamp
        self.isImage = isImage
    }
    
    enum MessageRole: String, Codable {
        case system
        case user
        case assistant
    }
}

struct OpenAIRequest: Encodable {
    let model: String
    let messages: [OpenAIMessage]
}

struct OpenAIMessage: Encodable {
    let role: String
    let content: String
}

struct OpenAIResponse: Decodable {
    struct Choice: Decodable {
        struct Message: Decodable {
            let role: String
            let content: String
        }
        let message: Message
    }
    let choices: [Choice]
}

struct OpenAIImageRequest: Encodable {
    let model: String
    let prompt: String
    let n: Int
    let size: String
}

struct OpenAIImageResponse: Decodable {
    struct ImageData: Decodable {
        let url: String?
    }
    let data: [ImageData]
}
