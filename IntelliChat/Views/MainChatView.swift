//
//  MainChatView.swift
//  IntelliChat
//
//  Created by Bayoumi on 10/06/2026.
//

import SwiftUI
import SwiftData

struct MainChatView: View {
    @StateObject private var viewModel: ChatViewModel
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ChatSession.date, order: .reverse) private var storedSessions: [ChatSession]
    
    init(apiKey: String) {
        _viewModel = StateObject(wrappedValue: ChatViewModel(apiKey: apiKey))
    }
    
    var body: some View {
        NavigationStack(path: $viewModel.navigationPath) {
            Group {
                if storedSessions.isEmpty {
                    ContentUnavailableView(
                        "No Chats Saved",
                        systemImage: "tray.2",
                        description: Text("Tap the icon above to create a persistent chat thread.")
                    )
                } else {
                    List {
                        ForEach(storedSessions) { session in
                            NavigationLink(value: session) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(session.title)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .lineLimit(1)
                                    
                                    Text(session.model)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                viewModel.deleteSession(storedSessions[index], in: modelContext)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Saved History")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { viewModel.createNewSession(in: modelContext) }) {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .navigationDestination(for: ChatSession.self) { session in
                ChatRoomView(viewModel: viewModel, sessionId: session.id)
            }
        }
        .onAppear {
            viewModel.setupContext(modelContext)
        }
    }
}
