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

/// Renders the bundled palm tree icon with a volume progress bar underneath in the menu bar.
struct MenuBarLabel: View {
    @ObservedObject var speaker: SpeakerState

    var body: some View {
        Image(nsImage: renderMenuBarImage())
    }

    private func renderMenuBarImage() -> NSImage {
        let width: CGFloat = 22
        let height: CGFloat = 22

        let image = NSImage(size: NSSize(width: width, height: height), flipped: false) { _ in
            NSColor.black.setStroke()
            NSColor.black.setFill()

            if self.speaker.power == "standby" {
                // Diagonal slash when off
                let slash = NSBezierPath()
                slash.move(to: NSPoint(x: 4, y: 3))
                slash.line(to: NSPoint(x: width - 4, y: height - 3))
                slash.lineWidth = 1.5
                slash.stroke()
                return true
            }

            // --- Volume progress bar (bottom, y=0 in non-flipped = bottom) ---
            let barHeight: CGFloat = 2.5
            let barInset: CGFloat = 1
            let barWidth = width - barInset * 2
            let barY: CGFloat = 0.5

            // Border
            let barRect = NSRect(x: barInset, y: barY, width: barWidth, height: barHeight)
            let border = NSBezierPath(rect: barRect)
            border.lineWidth = 0.75
            border.stroke()

            // Fill
            let fillFraction = CGFloat(self.speaker.volume / 100.0)
            let fillInset: CGFloat = 0.75
            let fillW = max(0, (barWidth - fillInset * 2) * fillFraction)
            let fillRect = NSRect(x: barInset + fillInset, y: barY + fillInset,
                                  width: fillW, height: barHeight - fillInset * 2)
            NSBezierPath.fill(fillRect)

            // --- Palm tree icon from bundled PNG (above bar) ---
            let palmSize: CGFloat = 16
            let palmX: CGFloat = (width - palmSize) / 2
            let palmY: CGFloat = 4.5

            if let url = Bundle.module.url(forResource: "palm-tree", withExtension: "png"),
               let palmImage = NSImage(contentsOf: url) {
                palmImage.draw(in: NSRect(x: palmX, y: palmY, width: palmSize, height: palmSize),
                               from: .zero, operation: .sourceOver, fraction: 1.0)
            }

            return true
        }

        image.isTemplate = true
        return image
    }
}
