//
//  ChatRoomView.swift
//  IntelliChat
//
//  Created by Bayoumi on 10/06/2026.
//

import SwiftUI
import SwiftData

struct ChatRoomView: View {
    @ObservedObject var viewModel: ChatViewModel
    let sessionId: UUID
    
    @Query private var sessions: [ChatSession]
    
    init(viewModel: ChatViewModel, sessionId: UUID) {
        self.viewModel = viewModel
        self.sessionId = sessionId
        let targetId = sessionId
        self._sessions = Query(filter: #Predicate<ChatSession> { $0.id == targetId })
    }
    
    var currentSession: ChatSession? {
        sessions.first
    }
    
    var body: some View {
        if let currentSession = currentSession {
            VStack(spacing: 0) {
                HStack {
                    Text("Engine Model:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Picker("Model", selection: Binding(
                        get: { currentSession.model },
                        set: { newValue in
                            currentSession.model = newValue
                            viewModel.selectedModel = newValue
                        }
                    )) {
                        ForEach(viewModel.availableModels, id: \.self) { model in
                            Text(model).tag(model)
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color(.systemBackground))
                
                Divider()
                
                ScrollViewReader { proxy in
                    ScrollView {
                        let sortedMessages = currentSession.messages.sorted(by: { $0.timestamp < $1.timestamp })
                        LazyVStack(spacing: 14) {
                            ForEach(sortedMessages) { message in
                                MessageBubble(message: message)
                            }
                            
                            if viewModel.isSending {
                                HStack {
                                    ProgressView()
                                        .padding(.horizontal, 4)
                                    Text("Thinking...")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Spacer()
                                }
                                .id("loadingIndicator")
                            }
                        }
                        .padding()
                    }
                    .onChange(of: currentSession.messages.count) { _ in
                        let sortedMessages = currentSession.messages.sorted(by: { $0.timestamp < $1.timestamp })
                        if let lastMessage = sortedMessages.last {
                            withAnimation { proxy.scrollTo(lastMessage.id, anchor: .bottom) }
                        }
                    }
                }
                
                Divider()
                
                HStack(spacing: 12) {
                    TextField((currentSession.model.contains("dall-e") || currentSession.model.contains("image")) ? "Describe the image you want..." : "Type a message...", text: $viewModel.inputMessage)
                        .textFieldStyle(.roundedBorder)
                        .disabled(viewModel.isSending)
                    
                    Button(action: {
                        viewModel.currentSessionId = currentSession.id
                        Task { await viewModel.sendCurrentMessage(for: currentSession) }
                    }) {
                        let isVisual = currentSession.model.contains("dall-e") || currentSession.model.contains("image")
                        Image(systemName: isVisual ? "paintpalette.fill" : "paperplane.fill")
                            .font(.body)
                            .foregroundColor(viewModel.inputMessage.isEmpty ? .secondary : .blue)
                    }
                    .disabled(viewModel.inputMessage.isEmpty || viewModel.isSending)
                }
                .padding()
                .background(Color(.systemBackground))
            }
            .navigationTitle(currentSession.title)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.selectedModel = currentSession.model
            }
        }
    }
}

