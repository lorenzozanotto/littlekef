import SwiftUI
import AppKit

// MARK: - 1985 Macintosh System 1 Theme

/// Pure 1-bit black & white, just like the original 512x342 Macintosh screen.
enum Mac {
    static let black = Color.black
    static let white = Color.white

    /// The Chicago Kare font name (PostScript name).
    static let chicagoFontName = "ChicagoKare-Regular"

    /// Register the bundled Chicago Kare font at app launch.
    static func registerFont() {
        guard let url = Bundle.module.url(forResource: "ChicagoKare-Regular", withExtension: "ttf") else {
            print("Warning: ChicagoKare-Regular.ttf not found in bundle")
            return
        }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }

    /// Returns a Chicago Kare Font at the given size, falling back to system serif.
    static func chicago(_ size: CGFloat) -> Font {
        .custom(chicagoFontName, size: size)
    }
}

// MARK: - Classic Mac Button (square, 1px black border, inverts on press)

struct MacButtonStyle: ButtonStyle {
    var isActive: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed || isActive
        configuration.label
            .font(Mac.chicago(14))
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .foregroundColor(pressed ? Mac.white : Mac.black)
            .background(pressed ? Mac.black : Mac.white)
            .overlay(
                Rectangle()
                    .stroke(Mac.black, lineWidth: 1)
            )
    }
}

/// Bold default button (double border like classic Mac "OK" button).
struct MacDefaultButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Mac.chicago(14).bold())
            .padding(.horizontal, 14)
            .padding(.vertical, 5)
            .foregroundColor(configuration.isPressed ? Mac.white : Mac.black)
            .background(configuration.isPressed ? Mac.black : Mac.white)
            .overlay(
                Rectangle()
                    .stroke(Mac.black, lineWidth: 2)
            )
    }
}

// MARK: - Classic Mac Title Bar (horizontal stripes)

/// Draws the classic Macintosh title bar with 6 horizontal lines on each side of the title.
struct MacTitleBar: View {
    let title: String
    var closeAction: (() -> Void)? = nil
    @State private var closeHovered = false

    var body: some View {
        HStack(spacing: 0) {
            // Close box
            if let closeAction {
                Button(action: closeAction) {
                    Rectangle()
                        .fill(closeHovered ? Mac.black : Mac.white)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Rectangle().stroke(Mac.black, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .onHover { hovering in
                    closeHovered = hovering
                }
                .padding(.trailing, 6)
            }

            // Left stripes
            MacStripes()

            // Title text in white box
            Text(title)
                .font(Mac.chicago(16))
                .foregroundColor(Mac.black)
                .padding(.horizontal, 8)
                .padding(.vertical, 1)
                .background(Mac.white)
                .fixedSize()

            // Right stripes
            MacStripes()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .background(Mac.white)
        .clipShape(MacTitleBarShape())
    }
}

/// Shape with rounded top corners and square bottom corners for the title bar.
struct MacTitleBarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let r: CGFloat = 6
        // Start at bottom-left (square corner)
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        // Left edge up to top-left curve
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        // Top-left rounded corner
        path.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY),
                          control: CGPoint(x: rect.minX, y: rect.minY))
        // Top edge to top-right curve
        path.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        // Top-right rounded corner
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r),
                          control: CGPoint(x: rect.maxX, y: rect.minY))
        // Right edge down to bottom-right (square corner)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        // Bottom edge
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Horizontal line pattern for the classic Mac title bar.
struct MacStripes: View {
    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 1.5) {
                ForEach(0..<6, id: \.self) { _ in
                    Rectangle()
                        .fill(Mac.black)
                        .frame(height: 1)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
        }
        .frame(height: 14)
    }
}

// MARK: - Dithered separator (checkerboard pattern)

struct MacSeparator: View {
    var body: some View {
        Canvas { context, size in
            for x in stride(from: 0, to: size.width, by: 2) {
                for y in stride(from: 0, to: size.height, by: 2) {
                    let evenCol = Int(x) % 4 == 0
                    let evenRow = Int(y) % 4 == 0
                    if evenCol == evenRow {
                        context.fill(
                            Path(CGRect(x: x, y: y, width: 1, height: 1)),
                            with: .color(Mac.black)
                        )
                    }
                }
            }
        }
        .frame(height: 2)
    }
}
