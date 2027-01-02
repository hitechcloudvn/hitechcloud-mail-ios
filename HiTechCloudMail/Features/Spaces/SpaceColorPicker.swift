import SwiftUI

/// No color (the accent), then the palette, in one row; the one picked ringed.
struct SpaceColorPicker: View {
    @Binding var color: String?
    @Environment(AppModel.self) private var app

    var body: some View {
        HStack(spacing: 0) {
            swatch(nil, label: Text("No color", comment: "Spaces: the colour choice for none (the accent)."))
            ForEach(app.palette, id: \.hex) { choice in
                swatch(choice.hex, label: choice.label)
            }
        }
        .padding(12)
    }

    private func swatch(_ hex: String?, label: Text) -> some View {
        let isPicked = color?.lowercased() == hex
        return Button { color = hex } label: {
            ZStack {
                if let fill = Color(engineHex: hex) {
                    Circle().fill(fill).padding(isPicked ? 5 : 4)
                } else {
                    Circle()
                        .strokeBorder(Color.textTertiary, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                        .padding(5)
                }
                if isPicked {
                    Circle().strokeBorder(Color.textPrimary, lineWidth: 2)
                }
            }
            .frame(width: 28, height: 28)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }
}
