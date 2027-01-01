import SwiftUI

/// "My Device" section card (loading, connected, or breathing empty state with shimmer CTA) —
/// mirrors `components/settings/MyDeviceSection.tsx`.
struct MyDeviceSection: View {
    let connectedDevice: KodaDevice?
    let isLoading: Bool
    let onFindDevice: () -> Void
    let onRequestReset: () -> Void

    @State private var breathe = false
    @State private var floatUp = false
    @State private var shimmerOffset: CGFloat = -220

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("MY DEVICE")
                .font(KodaFont.semiBold(11))
                .kerning(1.8)
                .foregroundStyle(Color(hex: "#E3BEB6"))

            if isLoading {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 0.1, green: 0.1, blue: 0.1).opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                            .foregroundStyle(KodaColors.brandOrange.opacity(0.35))
                    )
                    .frame(height: 140)
                    .overlay(ProgressView().tint(KodaColors.brandOrange))
            } else if let device = connectedDevice {
                connectedCard(device)
            } else {
                emptyCard
            }
        }
    }

    private func connectedCard(_ device: KodaDevice) -> some View {
        VStack(spacing: 22) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(KodaColors.border, lineWidth: 1)
                        )
                        .frame(width: 76, height: 76)

                    Image(systemName: "cpu.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(KodaColors.primaryPeach)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(device.deviceName)
                        .font(KodaFont.semiBold(18))
                        .foregroundStyle(.white)

                    HStack(spacing: 6) {
                        StatusDot(size: 8, color: KodaColors.teal, pulse: true)
                        Text("Battery \(device.batteryLevel.map { "\($0)%" } ?? "—")")
                            .font(KodaFont.regular(14))
                            .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.8))
                    }
                }
                Spacer()
            }

            Button {
                Haptics.warning()
                onRequestReset()
            } label: {
                Text("Reset device")
                    .font(KodaFont.semiBold(15))
                    .foregroundStyle(Color(red: 1.0, green: 0.35, blue: 0.35).opacity(0.95))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.red.opacity(0.32), lineWidth: 1)
                    )
            }
            .buttonStyle(KodaPressStyle(pressedScale: 0.97))
        }
        .padding(24)
        .background(KodaColors.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(KodaColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var emptyCard: some View {
        VStack(spacing: 20) {
            Image(systemName: "cpu")
                .font(.system(size: 46, weight: .light))
                .foregroundStyle(KodaColors.primaryPeach.opacity(0.35))
                .offset(y: floatUp ? -6 : 0)

            VStack(spacing: 5) {
                Text("No device linked")
                    .font(KodaFont.bold(18))
                    .foregroundStyle(.white)

                Text("Sync a KODA device to start capturing meetings")
                    .font(KodaFont.regular(13))
                    .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            }

            Button {
                Haptics.medium()
                onFindDevice()
            } label: {
                ZStack {
                    Text("Find a device")
                        .font(KodaFont.bold(17))
                        .foregroundStyle(KodaColors.orangeDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(KodaColors.brandOrange)

                    // Shimmer sweep overlay
                    LinearGradient(
                        colors: [.clear, .white.opacity(0.18), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: 90)
                    .rotationEffect(.degrees(18))
                    .offset(x: shimmerOffset)
                    .allowsHitTesting(false)
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(color: KodaColors.brandOrange.opacity(0.42), radius: 14)
            }
            .buttonStyle(KodaPressStyle(pressedScale: 0.97))
        }
        .padding(.vertical, 34)
        .padding(.horizontal, 24)
        .background(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.5))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
                .foregroundStyle(KodaColors.brandOrange.opacity(breathe ? 0.65 : 0.25))
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                breathe = true
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                floatUp = true
            }
            withAnimation(.linear(duration: 2.8).repeatForever(autoreverses: false)) {
                shimmerOffset = 220
            }
        }
    }
}
