//
//  MessageBubble.swift
//  IntelliChat
//
//  Created by Bayoumi on 10/06/2026.
//

import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.role == .user { Spacer() }
            
            if message.isImage {
                AsyncImage(url: URL(string: message.content)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 220, height: 220)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 260)
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    case .failure:
                        VStack(spacing: 6) {
                            Image(systemName: "exclamationmark.icloud.fill")
                                .foregroundColor(.red)
                            Text("Failed to render image.")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .frame(width: 220, height: 220)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                Text(message.content)
                    .font(.body)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(bubbleColor)
                    .foregroundColor(textColor)
                    .cornerRadius(16)
                    .frame(maxWidth: .infinity, alignment: message.role == .user ? .trailing : .leading)
            }
            
            if message.role != .user { Spacer() }
        }
    }
    
    private var bubbleColor: Color {
        switch message.role {
        case .user: return .blue
        case .assistant: return Color(.systemGray5)
        case .system: return Color(.systemRed).opacity(0.1)
        }
    }
    
    private var textColor: Color {
        message.role == .user ? .white : .primary
    }
}
