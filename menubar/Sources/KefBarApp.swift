import SwiftUI
import AppKit

@main
struct LittleKefApp: App {
    @StateObject private var speaker = SpeakerState()

    init() {
        Mac.registerFont()
    }

    var body: some Scene {
        MenuBarExtra {
            VolumeMenuView(speaker: speaker)
        } label: {
            MenuBarLabel(speaker: speaker)
        }
        .menuBarExtraStyle(.window)
    }
}

/// Renders a tiny volume bar icon directly in the menu bar.
struct MenuBarLabel: View {
    @ObservedObject var speaker: SpeakerState

    var body: some View {
        Image(nsImage: renderMenuBarImage())
    }

    private func renderMenuBarImage() -> NSImage {
        let width: CGFloat = 24
        let height: CGFloat = 18
        let barHeight: CGFloat = 10
        let barWidth: CGFloat = 18
        let barX: CGFloat = (width - barWidth) / 2
        let barY: CGFloat = (height - barHeight) / 2

        let image = NSImage(size: NSSize(width: width, height: height), flipped: false) { rect in
            // Use template-compatible drawing (black only, system handles dark/light)
            NSColor.black.setStroke()
            NSColor.black.setFill()

            if self.speaker.power == "standby" {
                // Draw a small "slash" speaker icon when off
                let slash = NSBezierPath()
                slash.move(to: NSPoint(x: 4, y: 3))
                slash.line(to: NSPoint(x: width - 4, y: height - 3))
                slash.lineWidth = 1.5
                slash.stroke()
                return true
            }

            // Outer border
            let borderRect = NSRect(x: barX, y: barY, width: barWidth, height: barHeight)
            let border = NSBezierPath(rect: borderRect)
            border.lineWidth = 1
            border.stroke()

            // Fill based on volume
            let fillFraction = CGFloat(self.speaker.volume / 100.0)
            let inset: CGFloat = 1.5
            let fillWidth = max(0, (barWidth - inset * 2) * fillFraction)
            let fillRect = NSRect(x: barX + inset, y: barY + inset,
                                  width: fillWidth, height: barHeight - inset * 2)
            NSBezierPath.fill(fillRect)

            return true
        }

        image.isTemplate = true
        return image
    }
}
