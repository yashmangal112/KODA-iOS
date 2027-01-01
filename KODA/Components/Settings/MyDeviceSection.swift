import SwiftUI

/// "My Device" section card using the actual KODA pocket device image (`koda-device`).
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
                .foregroundStyle(KodaColors.muted)

            if isLoading {
                RoundedRectangle(cornerRadius: 16)
                    .fill(KodaColors.card.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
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
        VStack(spacing: 20) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.04))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(KodaColors.border, lineWidth: 1)
                        )
                        .frame(width: 74, height: 84)

                    Image("koda-device")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 62)
                        .shadow(color: .black.opacity(0.55), radius: 8, y: 4)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(device.deviceName)
                        .font(KodaFont.semiBold(18))
                        .foregroundStyle(KodaColors.onSurface)

                    HStack(spacing: 6) {
                        StatusDot(size: 8, color: KodaColors.deviceGreen, pulse: true)
                        Text("Connected · Battery \(device.batteryLevel.map { "\($0)%" } ?? "—")")
                            .font(KodaFont.regular(13.5))
                            .foregroundStyle(KodaColors.muted)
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
                    .foregroundStyle(KodaColors.errorSoft)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(KodaColors.danger.opacity(0.32), lineWidth: 1)
                    )
            }
            .buttonStyle(KodaPressStyle(pressedScale: 0.97))
        }
        .padding(20)
        .background(KodaColors.card)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(KodaColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var emptyCard: some View {
        VStack(spacing: 20) {
            Image("koda-device")
                .resizable()
                .scaledToFit()
                .frame(height: 68)
                .opacity(0.55)
                .offset(y: floatUp ? -6 : 0)

            VStack(spacing: 5) {
                Text("No device linked")
                    .font(KodaFont.bold(18))
                    .foregroundStyle(KodaColors.onSurface)

                Text("Sync a KODA device to start capturing meetings")
                    .font(KodaFont.regular(13))
                    .foregroundStyle(KodaColors.muted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            }

            Button {
                Haptics.medium()
                onFindDevice()
            } label: {
                ZStack {
                    Text("Find a device")
                        .font(KodaFont.bold(16))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(KodaColors.orangeGradient)

                    LinearGradient(
                        colors: [.clear, .white.opacity(0.20), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: 90)
                    .rotationEffect(.degrees(18))
                    .offset(x: shimmerOffset)
                    .allowsHitTesting(false)
                }
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: KodaColors.brandOrange.opacity(0.35), radius: 14, y: 4)
            }
            .buttonStyle(KodaPressStyle(pressedScale: 0.97))
        }
        .padding(.vertical, 32)
        .padding(.horizontal, 24)
        .background(KodaColors.card.opacity(0.65))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [7, 5]))
                .foregroundStyle(KodaColors.brandOrange.opacity(breathe ? 0.65 : 0.25))
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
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
