import SwiftUI
import Combine

@MainActor
class SpeakerState: ObservableObject {
    @Published var volume: Double = 0
    @Published var source: String = "unknown"
    @Published var power: String = "unknown"
    @Published var playing: Bool = false
    @Published var title: String = ""
    @Published var deviceName: String = "KEF Speaker"
    @Published var isLoading: Bool = true
    @Published var error: String?

    /// Tracks whether the user is actively dragging the slider.
    @Published var isDragging: Bool = false

    private var pollTimer: Timer?
    private var lastSetVolume: Double?

    var menuBarTitle: String {
        if power == "standby" { return "Off" }
        return "\(Int(volume))%"
    }

    var menuBarIcon: String {
        if power == "standby" { return "speaker.slash.fill" }
        if volume == 0 { return "speaker.fill" }
        if volume < 33 { return "speaker.wave.1.fill" }
        if volume < 66 { return "speaker.wave.2.fill" }
        return "speaker.wave.3.fill"
    }

    init() {
        fetchDeviceName()
        startPolling()
    }

    private func fetchDeviceName() {
        Task {
            if let name = try? await KefCLI.getDeviceName() {
                self.deviceName = name
            }
        }
    }

    func refresh() {
        Task {
            do {
                let status = try await KefCLI.getStatus()
                // Don't overwrite volume while the user is dragging
                if !isDragging {
                    self.volume = Double(status.volume)
                }
                self.source = status.source
                self.power = status.power
                self.playing = status.playing
                self.title = status.title
                self.error = nil
                self.isLoading = false
            } catch {
                self.error = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func setVolume(_ newVolume: Double) {
        let clamped = min(max(newVolume, 0), 100)
        self.volume = clamped
        lastSetVolume = clamped

        Task {
            do {
                try await KefCLI.setVolume(Int(clamped))
                self.error = nil
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    func volumeUp() {
        Task {
            do {
                let newVol = try await KefCLI.volumeUp(1)
                if newVol >= 0 { self.volume = Double(newVol) }
                self.error = nil
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    func volumeDown() {
        Task {
            do {
                let newVol = try await KefCLI.volumeDown(1)
                if newVol >= 0 { self.volume = Double(newVol) }
                self.error = nil
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    func togglePlayPause() {
        Task {
            do {
                try await KefCLI.togglePlayPause()
                // Small delay then refresh to get updated state
                try? await Task.sleep(for: .milliseconds(500))
                refresh()
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    func nextTrack() {
        Task {
            do {
                try await KefCLI.nextTrack()
                try? await Task.sleep(for: .milliseconds(500))
                refresh()
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    func previousTrack() {
        Task {
            do {
                try await KefCLI.previousTrack()
                try? await Task.sleep(for: .milliseconds(500))
                refresh()
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    func togglePower() {
        Task {
            do {
                if power == "standby" {
                    try await KefCLI.powerOn()
                    try await KefCLI.setSource("usb")
                    self.source = "usb"
                    try? await Task.sleep(for: .seconds(1))
                    try? await KefCLI.setSource("usb")
                } else {
                    try await KefCLI.powerOff()
                    try? await Task.sleep(for: .seconds(1))
                }
                refresh()
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    func setSource(_ source: String) {
        Task {
            do {
                try await KefCLI.setSource(source)
                self.source = source
                self.error = nil
            } catch {
                self.error = error.localizedDescription
            }
        }
    }

    private func startPolling() {
        refresh()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
    }

    deinit {
        pollTimer?.invalidate()
    }
}
