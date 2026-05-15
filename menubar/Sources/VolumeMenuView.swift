import SwiftUI

struct VolumeMenuView: View {
    @ObservedObject var speaker: SpeakerState

    private let sources = ["wifi", "bluetooth", "tv", "optical", "coaxial", "analog", "usb"]

    var body: some View {
        VStack(spacing: 0) {
            // Classic Mac title bar with stripes
            MacTitleBar(title: speaker.deviceName) {
                NSApplication.shared.terminate(nil)
            }

            // Window content
            VStack(spacing: 0) {
                if speaker.isLoading {
                    loadingView
                } else if speaker.power == "standby" {
                    standbyView
                } else {
                    volumeSection
                    macDivider
                    playbackSection
                    macDivider
                    sourceSection
                }

                macDivider
                footer
            }
            .padding(10)
        }
        .background(Mac.white)
        .padding(2)
        .background(Mac.white)
        .frame(width: 280)
    }

    // MARK: - Loading

    private var loadingView: some View {
        VStack(spacing: 6) {
            Text("Connecting to speaker...")
                .font(.system(size: 12, design: .serif))
                .foregroundColor(Mac.black)
            // Classic Mac "barber pole" feel
            HStack(spacing: 2) {
                ForEach(0..<8, id: \.self) { _ in
                    Rectangle()
                        .fill(Mac.black)
                        .frame(width: 4, height: 8)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 50)
    }

    // MARK: - Standby

    private var standbyView: some View {
        VStack(spacing: 8) {
            // Classic Mac icon style
            Text("\u{23FB}")  // power symbol
                .font(.system(size: 24))
                .foregroundColor(Mac.black)

            Text("Speaker is in standby.")
                .font(.system(size: 12, design: .serif))
                .foregroundColor(Mac.black)

            Button("Wake Up") {
                speaker.togglePower()
            }
            .buttonStyle(MacDefaultButtonStyle())
        }
        .frame(maxWidth: .infinity, minHeight: 60)
        .padding(.vertical, 6)
    }

    // MARK: - Volume

    private var volumeSection: some View {
        VStack(spacing: 8) {
            // Volume label row
            HStack {
                Text("Volume")
                    .font(.system(size: 12, weight: .bold, design: .serif))
                    .foregroundColor(Mac.black)

                Spacer()

                Text("\(Int(speaker.volume))%")
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(Mac.black)
            }

            // Classic Mac-style fill bar
            classicVolumeBar

            // Controls row
            HStack(spacing: 8) {
                Button {
                    speaker.volumeDown()
                } label: {
                    Image(systemName: "speaker.minus")
                        .font(.system(size: 11))
                }
                .buttonStyle(MacButtonStyle())

                // Use a native slider but tinted black
                Slider(value: $speaker.volume, in: 0...100, step: 1) { dragging in
                    speaker.isDragging = dragging
                    if !dragging {
                        speaker.setVolume(speaker.volume)
                    }
                }
                .tint(Mac.black)

                Button {
                    speaker.volumeUp()
                } label: {
                    Image(systemName: "speaker.plus")
                        .font(.system(size: 11))
                }
                .buttonStyle(MacButtonStyle())
            }
        }
        .padding(.vertical, 4)
    }

    /// Classic Macintosh progress-bar style volume indicator.
    private var classicVolumeBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Empty bar
                Rectangle()
                    .fill(Mac.white)

                // Filled portion
                Rectangle()
                    .fill(Mac.black)
                    .frame(width: geo.size.width * CGFloat(speaker.volume / 100.0))
            }
        }
        .frame(height: 10)
        .overlay(Rectangle().stroke(Mac.black, lineWidth: 1))
    }

    // MARK: - Playback

    private var playbackSection: some View {
        VStack(spacing: 6) {
            if !speaker.title.isEmpty {
                HStack(spacing: 4) {
                    // Blinking "play" indicator
                    if speaker.playing {
                        Text("\u{25B6}")
                            .font(.system(size: 9))
                            .foregroundColor(Mac.black)
                    }
                    Text(speaker.title)
                        .font(.system(size: 11, design: .serif))
                        .lineLimit(1)
                        .foregroundColor(Mac.black)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Transport controls
            HStack(spacing: 12) {
                Spacer()

                Button {
                    speaker.previousTrack()
                } label: {
                    Text("\u{23EE}")
                        .font(.system(size: 16))
                }
                .buttonStyle(MacButtonStyle())

                Button {
                    speaker.togglePlayPause()
                } label: {
                    Text(speaker.playing ? "\u{23F8}" : "\u{25B6}")
                        .font(.system(size: 16))
                }
                .buttonStyle(MacDefaultButtonStyle())

                Button {
                    speaker.nextTrack()
                } label: {
                    Text("\u{23ED}")
                        .font(.system(size: 16))
                }
                .buttonStyle(MacButtonStyle())

                Spacer()
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Source

    private var sourceSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Input Source")
                .font(.system(size: 12, weight: .bold, design: .serif))
                .foregroundColor(Mac.black)

            // Radio-button style source list (classic Mac feel)
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 3) {
                ForEach(sources, id: \.self) { src in
                    Button {
                        speaker.setSource(src)
                    } label: {
                        HStack(spacing: 4) {
                            // Classic radio button
                            Circle()
                                .stroke(Mac.black, lineWidth: 1)
                                .frame(width: 10, height: 10)
                                .overlay(
                                    Circle()
                                        .fill(speaker.source == src ? Mac.black : Mac.white)
                                        .frame(width: 5, height: 5)
                                )

                            Text(sourceLabel(src))
                                .font(.system(size: 11, design: .serif))
                                .foregroundColor(Mac.black)

                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            if let error = speaker.error {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 10))
                    .foregroundColor(Mac.black)
                Text(error)
                    .font(.system(size: 10, design: .serif))
                    .foregroundColor(Mac.black)
                    .lineLimit(1)
            }

            Spacer()

            // Power button
            Button {
                speaker.togglePower()
            } label: {
                Text(speaker.power == "standby" ? "Power On" : "Shut Down")
            }
            .buttonStyle(MacButtonStyle())
        }
        .padding(.top, 2)
    }

    // MARK: - Helpers

    private var macDivider: some View {
        Rectangle()
            .fill(Mac.black)
            .frame(height: 1)
            .padding(.vertical, 2)
    }

    private func sourceLabel(_ source: String) -> String {
        switch source {
        case "wifi": return "Wi-Fi"
        case "bluetooth": return "Bluetooth"
        case "tv": return "TV"
        case "optical": return "Optical"
        case "coaxial": return "Coaxial"
        case "analog": return "Analog"
        case "usb": return "USB"
        default: return source
        }
    }
}
