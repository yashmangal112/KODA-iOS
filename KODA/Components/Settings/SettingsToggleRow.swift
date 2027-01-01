import SwiftUI

/// Custom animated preference toggle row — mirrors `components/settings/SettingsToggleRow.tsx`.
struct SettingsToggleRow: View {
    let label: String
    @Binding var isOn: Bool
    var disabled: Bool = false

    var body: some View {
        Button {
            guard !disabled else { return }
            Haptics.selection()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.68)) {
                isOn.toggle()
            }
        } label: {
            HStack(spacing: 16) {
                Text(label)
                    .font(KodaFont.regular(16))
                    .foregroundStyle(KodaColors.onSurface)
                    .multilineTextAlignment(.leading)

                Spacer()

                ZStack(alignment: isOn ? .trailing : .leading) {
                    Capsule()
                        .fill(isOn ? KodaColors.brandOrange : KodaColors.surfaceHighest)
                        .frame(width: 44, height: 24)

                    Circle()
                        .fill(Color.white)
                        .frame(width: 20, height: 20)
                        .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                        .padding(.horizontal, 2)
                }
            }
            .padding(16)
            .opacity(disabled ? 0.45 : 1.0)
        }
        .buttonStyle(.plain)
    }
}
