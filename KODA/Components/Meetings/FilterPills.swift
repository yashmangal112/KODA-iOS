import SwiftUI

/// Horizontal filter tabs (`All` · `Team` · `Personal`) matching the HTML sheet
/// with smooth `matchedGeometryEffect` active capsule and luminous orange glow.
struct FilterPills: View {
    @Binding var active: MeetingFilter
    @Namespace private var pillNamespace

    var body: some View {
        HStack(spacing: 10) {
            ForEach(MeetingFilter.allCases) { filter in
                let isSelected = active == filter
                Button {
                    guard active != filter else { return }
                    Haptics.selection()
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                        active = filter
                    }
                } label: {
                    Text(filter.label)
                        .font(isSelected ? KodaFont.bold(13.5) : KodaFont.medium(13.5))
                        .foregroundStyle(isSelected ? Color.white : KodaColors.onSurfaceMuted)
                        .padding(.horizontal, 20)
                        .frame(height: 36)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(KodaColors.orangeGradient)
                                    .shadow(color: KodaColors.brandOrange.opacity(0.32), radius: 10, y: 4)
                                    .matchedGeometryEffect(id: "activeFilterPill", in: pillNamespace)
                            } else {
                                Capsule()
                                    .fill(KodaColors.surfaceHigh)
                                    .overlay(
                                        Capsule().stroke(Color(hex: "#333333"), lineWidth: 1)
                                    )
                            }
                        }
                }
                .buttonStyle(KodaPressStyle(pressedScale: 0.94))
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
    }
}
