import SwiftUI

/// Live transcript polling badge — mirrors `components/TranscriptPollingIndicator.tsx`.
struct TranscriptPollingIndicator: View {
    let isPolling: Bool
    let lastUpdated: Date?

    @State private var spinning = false

    var body: some View {
        if isPolling || lastUpdated != nil {
            HStack(spacing: 6) {
                if isPolling {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(KodaColors.brandOrange)
                        .rotationEffect(.degrees(spinning ? 360 : 0))
                        .onAppear {
                            withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
                                spinning = true
                            }
                        }
                    Text("Live updating...")
                        .font(KodaFont.medium(12))
                        .foregroundStyle(KodaColors.brandOrange)
                } else if let lastUpdated {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(KodaColors.teal)
                    Text("Updated \(DateUtils.formatRelativeUpdate(lastUpdated))")
                        .font(KodaFont.medium(12))
                        .foregroundStyle(KodaColors.teal)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(KodaColors.orangeLight.opacity(0.10))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(KodaColors.orangeLight.opacity(0.20), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}
