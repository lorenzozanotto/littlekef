import SwiftUI

struct VolumeMenuView: View {
    @ObservedObject var speaker: SpeakerState

    private let sources = ["wifi", "bluetooth", "tv", "optical", "coaxial", "analog", "usb"]

    var body: some View {
        VStack(spacing: 12) {
            // Header
            header

            if speaker.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 60)
            } else if speaker.power == "standby" {
                standbyView
            } else {
                // Volume control
                volumeSection

                Divider()

                // Now playing / playback
                playbackSection

                Divider()

                // Source picker
                sourceSection
            }

            Divider()

            // Footer
            footer
        }
        .padding(16)
        .frame(width: 280)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Image(systemName: speaker.menuBarIcon)
                .font(.title2)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 2) {
                Text(speaker.deviceName)
                    .font(.headline)
                if speaker.power != "standby" {
                    Text(speaker.source.capitalized)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button {
                speaker.togglePower()
            } label: {
                Image(systemName: speaker.power == "standby" ? "power.circle" : "power.circle.fill")
                    .font(.title2)
                    .foregroundColor(speaker.power == "standby" ? .secondary : .green)
            }
            .buttonStyle(.plain)
            .help(speaker.power == "standby" ? "Power on" : "Power off")
        }
    }

    // MARK: - Standby

    private var standbyView: some View {
        VStack(spacing: 8) {
            Text("Speaker is in standby")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Press the power button to turn on")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, minHeight: 40)
    }

    // MARK: - Volume

    private var volumeSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Volume")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(speaker.volume))%")
                    .font(.system(.title3, design: .rounded, weight: .semibold))
                    .monospacedDigit()
            }

            HStack(spacing: 12) {
                Button {
                    speaker.volumeDown()
                } label: {
                    Image(systemName: "speaker.minus.fill")
                        .font(.body)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)

                Slider(value: $speaker.volume, in: 0...100, step: 1) { dragging in
                    speaker.isDragging = dragging
                    if !dragging {
                        speaker.setVolume(speaker.volume)
                    }
                }

                Button {
                    speaker.volumeUp()
                } label: {
                    Image(systemName: "speaker.plus.fill")
                        .font(.body)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Playback

    private var playbackSection: some View {
        VStack(spacing: 8) {
            if !speaker.title.isEmpty {
                Text(speaker.title)
                    .font(.subheadline)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 20) {
                Spacer()

                Button {
                    speaker.previousTrack()
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.title3)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.primary)

                Button {
                    speaker.togglePlayPause()
                } label: {
                    Image(systemName: speaker.playing ? "pause.circle.fill" : "play.circle.fill")
                        .font(.title)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.primary)

                Button {
                    speaker.nextTrack()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.title3)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.primary)

                Spacer()
            }
        }
    }

    // MARK: - Source

    private var sourceSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Source")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 4) {
                ForEach(sources, id: \.self) { src in
                    Button {
                        speaker.setSource(src)
                    } label: {
                        Text(sourceLabel(src))
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(speaker.source == src ? Color.accentColor : Color.clear)
                            )
                            .foregroundStyle(speaker.source == src ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            if let error = speaker.error {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.yellow)
                    .font(.caption)
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private func sourceLabel(_ source: String) -> String {
        switch source {
        case "wifi": return "WiFi"
        case "bluetooth": return "BT"
        case "tv": return "TV"
        case "optical": return "OPT"
        case "coaxial": return "COAX"
        case "analog": return "AUX"
        case "usb": return "USB"
        default: return source.uppercased()
        }
    }
}
