import SwiftUI

/// Horizontal filter tabs (`All` · `Team` · `Personal`) with a smooth iOS
/// `matchedGeometryEffect` sliding capsule highlight.
struct FilterPills: View {
    @Binding var active: MeetingFilter
    @Namespace private var pillNamespace

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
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
                            .font(KodaFont.medium(12))
                            .kerning(0.8)
                            .foregroundStyle(isSelected ? KodaColors.orangeDark : KodaColors.onSurface)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 9)
                            .background {
                                if isSelected {
                                    Capsule()
                                        .fill(KodaColors.brandOrange)
                                        .matchedGeometryEffect(id: "activeFilterPill", in: pillNamespace)
                                } else {
                                    Capsule()
                                        .fill(KodaColors.surfaceHigh)
                                        .overlay(
                                            Capsule().stroke(KodaColors.border, lineWidth: 1)
                                        )
                                }
                            }
                    }
                    .buttonStyle(KodaPressStyle(pressedScale: 0.94))
                }
            }
            .padding(.vertical, 4)
        }
    }
}
