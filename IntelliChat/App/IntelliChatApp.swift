//
//  IntelliChatApp.swift
//  IntelliChat
//
//  Created by Bayoumi on 10/06/2026.
//

import SwiftUI
import SwiftData

@main
struct IntelliChatApp: App {
    var body: some Scene {
        WindowGroup {
            MainChatView(apiKey: "_")
                .modelContainer(for: [ChatSession.self, ChatMessage.self])
        }
    }
}
