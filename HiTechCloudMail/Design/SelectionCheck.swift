import SwiftUI

/// A picked thread's mark, where its sender's picture was: a circle in the accent with the
/// kit's check. Drawn only; the row says whether it is selected (a trait, not this).
struct SelectionCheck: View {
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(Color.accent)
            .frame(width: size, height: size)
            .overlay {
                Icon(.check, size: size / 2)
                    .foregroundStyle(Color.onAccent)
            }
            .accessibilityHidden(true)
    }
}

#Preview {
    SelectionCheck(size: 40)
        .padding()
}
