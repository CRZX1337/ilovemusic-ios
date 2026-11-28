//
//  ilovemusic_iosApp.swift
//  ilovemusic-ios
//

import SwiftUI

@main
struct ilovemusic_iosApp: App {
    @State private var player = RadioPlayer()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(player)
        }
    }
}
