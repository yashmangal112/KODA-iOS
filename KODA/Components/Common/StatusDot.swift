import SwiftUI

/// Pulsing status indicator dot — mirrors `constants/StatusDot.tsx`.
struct StatusDot: View {
    var size: CGFloat = 8
    var color: Color = KodaColors.brandOrange
    var inactiveColor: Color = KodaColors.inactiveDot
    var pulse: Bool = false
    var active: Bool = true

    @State private var isPulsing = false

    var body: some View {
        Circle()
            .fill(active ? color : inactiveColor)
            .frame(width: size, height: size)
            .scaleEffect(pulse && isPulsing ? 1.25 : 1.0)
            .opacity(pulse && isPulsing ? 0.30 : 1.0)
            .onAppear {
                guard pulse else { return }
                withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
    }
}
