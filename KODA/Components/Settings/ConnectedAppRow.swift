import SwiftUI

/// Single integration row inside Connected Apps card —
/// mirrors `components/settings/ConnectedAppRow.tsx`.
struct ConnectedAppRow: View {
    let app: AppIntegration
    let onConnect: (String) -> Void
    let onDisconnect: (String) -> Void

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 40, height: 40)

                Image(systemName: app.systemIcon)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(KodaColors.onSurface.opacity(0.85))
            }

            Text(app.label)
                .font(KodaFont.regular(16))
                .foregroundStyle(KodaColors.onSurface)

            Spacer()

            if app.connected {
                Button {
                    Haptics.light()
                    onDisconnect(app.id)
                } label: {
                    Text("Connected")
                        .font(KodaFont.semiBold(11))
                        .kerning(0.4)
                        .foregroundStyle(KodaColors.teal)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(KodaColors.teal.opacity(0.12))
                        .clipShape(Capsule())
                }
                .buttonStyle(KodaPressStyle(pressedScale: 0.94))
            } else {
                Button {
                    Haptics.light()
                    onConnect(app.id)
                } label: {
                    Text("Connect")
                        .font(KodaFont.semiBold(11))
                        .kerning(0.4)
                        .foregroundStyle(KodaColors.primaryPeach)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .overlay(
                            Capsule().stroke(KodaColors.primaryPeach, lineWidth: 1)
                        )
                }
                .buttonStyle(KodaPressStyle(pressedScale: 0.94))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
