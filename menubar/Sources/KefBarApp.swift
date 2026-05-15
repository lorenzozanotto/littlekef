import SwiftUI

@main
struct LittleKefApp: App {
    @StateObject private var speaker = SpeakerState()

    var body: some Scene {
        MenuBarExtra {
            VolumeMenuView(speaker: speaker)
        } label: {
            Label(speaker.menuBarTitle, systemImage: speaker.menuBarIcon)
        }
        .menuBarExtraStyle(.window)
    }
}
