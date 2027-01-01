import SwiftUI

/// Displays KODA hardware device connection status and battery level —
/// mirrors `components/meetings/DeviceStatusStrip.tsx`.
struct DeviceStatusStrip: View {
    let connected: Bool
    let batteryLevel: Int
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button {
            onTap?()
        } label: {
            HStack {
                HStack(spacing: 10) {
                    if connected {
                        StatusDot(color: KodaColors.brandOrange, pulse: true)
                    } else {
                        StatusDot(active: false)
                    }

                    Text(connected ? "KODA DEVICE CONNECTED" : "KODA DEVICE OFFLINE")
                        .font(KodaFont.semiBold(11))
                        .kerning(1.6)
                        .foregroundStyle(connected ? KodaColors.onSurface : Color(hex: "#E3BEB6").opacity(0.5))
                }

                Spacer()

                if connected {
                    HStack(spacing: 5) {
                        Text("\(batteryLevel)%")
                            .font(KodaFont.medium(12))
                            .foregroundStyle(KodaColors.onSurfaceVariant)
                        Image(systemName: batteryIcon)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(KodaColors.onSurfaceVariant)
                    }
                } else {
                    Text("Tap to connect")
                        .font(KodaFont.medium(11))
                        .kerning(0.5)
                        .foregroundStyle(KodaColors.brandOrange)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(KodaColors.surfaceLow)
            .overlay(
                RoundedRectangle(cornerRadius: KodaRadii.cardCompact)
                    .stroke(connected ? KodaColors.border : Color.white.opacity(0.04), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: KodaRadii.cardCompact))
            .opacity(connected ? 1.0 : 0.78)
        }
        .buttonStyle(KodaPressStyle(pressedScale: 0.985))
    }

    private var batteryIcon: String {
        switch batteryLevel {
        case 91...100: return "battery.100"
        case 66...90: return "battery.75"
        case 36...65: return "battery.50"
        case 11...35: return "battery.25"
        default: return "battery.0"
        }
    }
}
