import SwiftUI
import Combine

/// Three-dot sequential pulse loader — mirrors `components/KodaDotsLoader.tsx`.
struct KodaDotsLoader: View {
    var size: CGFloat = 7
    var spacing: CGFloat = 8
    var activeColor: Color = KodaColors.brandOrange
    var inactiveColor: Color = KodaColors.surfaceHigh

    @State private var activeIndex: Int = 0
    private let timer = Timer.publish(every: 0.28, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<3, id: \.self) { index in
                let isActive = index == activeIndex
                Circle()
                    .fill(isActive ? activeColor : inactiveColor)
                    .frame(width: size, height: size)
                    .scaleEffect(isActive ? 1.45 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: activeIndex)
            }
        }
        .onReceive(timer) { _ in
            activeIndex = (activeIndex + 1) % 3
        }
    }
}
