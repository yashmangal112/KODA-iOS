import SwiftUI

/// Displays KODA hardware connection status using the actual `koda-device` image.
/// Supports three clean states:
/// - `.connecting`: Spinning amber dashed ring + `"CONNECTING TO KODA…"`
/// - `.connected`: Actual device image with pulsing green dot, `"KODA DEVICE CONNECTED"`,
///                 `"Ready on the table"`, and custom green battery indicator
/// - `.offline`: Subtle muted strip prompting user to tap & connect
struct DeviceStatusStrip: View {
    enum ConnectionState: Equatable {
        case offline
        case connecting
        case connected
    }

    let state: ConnectionState
    let batteryLevel: Int
    var onTap: (() -> Void)? = nil

    @State private var spin = false
    @State private var pingPulse = false
    @State private var dotBlink = false

    var body: some View {
        Button {
            onTap?()
        } label: {
            HStack(spacing: 12) {
                // Device image / connecting spinner
                ZStack {
                    switch state {
                    case .connecting:
                        Circle()
                            .stroke(style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                            .foregroundStyle(KodaColors.amber)
                            .frame(width: 24, height: 24)
                            .rotationEffect(.degrees(spin ? 360 : 0))
                    case .connected:
                        ZStack(alignment: .topTrailing) {
                            Image("koda-device")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 26, height: 36)
                                .shadow(color: .black.opacity(0.6), radius: 5, y: 3)

                            ZStack {
                                Circle()
                                    .fill(KodaColors.deviceGreen.opacity(pingPulse ? 0 : 0.6))
                                    .frame(width: 9, height: 9)
                                    .scaleEffect(pingPulse ? 2.1 : 1.0)

                                Circle()
                                    .fill(KodaColors.deviceGreen)
                                    .frame(width: 9, height: 9)
                                    .overlay(
                                        Circle().stroke(KodaColors.card, lineWidth: 2)
                                    )
                            }
                            .offset(x: 3, y: -2)
                        }
                    case .offline:
                        Image("koda-device")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 34)
                            .opacity(0.38)
                            .grayscale(0.6)
                    }
                }
                .frame(width: 28, height: 36)

                // Status text
                VStack(alignment: .leading, spacing: 2) {
                    switch state {
                    case .connecting:
                        HStack(spacing: 8) {
                            Circle()
                                .fill(KodaColors.amber)
                                .frame(width: 7, height: 7)
                                .opacity(dotBlink ? 0.25 : 1.0)
                            Text("CONNECTING TO KODA…")
                                .font(KodaFont.bold(11))
                                .kerning(0.9)
                                .foregroundStyle(KodaColors.amber)
                        }
                    case .connected:
                        Text("KODA DEVICE CONNECTED")
                            .font(KodaFont.bold(11))
                            .kerning(1.3)
                            .foregroundStyle(KodaColors.onSurface)
                        Text("Ready on the table")
                            .font(KodaFont.regular(11))
                            .foregroundStyle(KodaColors.muted)
                    case .offline:
                        Text("KODA DEVICE OFFLINE")
                            .font(KodaFont.bold(11))
                            .kerning(1.3)
                            .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                        Text("Tap to connect a device")
                            .font(KodaFont.regular(11))
                            .foregroundStyle(KodaColors.brandOrange)
                    }
                }

                Spacer(minLength: 4)

                // Battery bar (only when connected)
                if state == .connected {
                    HStack(spacing: 7) {
                        Text("\(batteryLevel)%")
                            .font(KodaFont.medium(13))
                            .foregroundStyle(KodaColors.muted)
                            .monospacedDigit()

                        KodaBatteryGlyph(level: batteryLevel)
                    }
                    .transition(.opacity)
                }
            }
            .padding(.leading, 12)
            .padding(.trailing, 16)
            .frame(height: 54)
            .background(KodaColors.card)
            .overlay(
                RoundedRectangle(cornerRadius: KodaRadii.cardCompact)
                    .stroke(
                        state == .connecting ? KodaColors.amber.opacity(0.35) : KodaColors.border,
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: KodaRadii.cardCompact))
        }
        .buttonStyle(KodaPressStyle(pressedScale: 0.985))
        .onAppear {
            withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                spin = true
            }
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: false)) {
                pingPulse = true
            }
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                dotBlink = true
            }
        }
    }
}

/// Crisp custom battery glyph matching the HTML home sheet.
private struct KodaBatteryGlyph: View {
    let level: Int

    private var clampedFraction: CGFloat {
        CGFloat(max(0, min(100, level))) / 100.0
    }

    private var fillColor: Color {
        if level > 25 { return KodaColors.deviceGreen }
        if level > 10 { return KodaColors.amber }
        return KodaColors.danger
    }

    var body: some View {
        HStack(spacing: 1.5) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .stroke(Color(hex: "#8D827E"), lineWidth: 1.4)
                    .frame(width: 21, height: 11)

                RoundedRectangle(cornerRadius: 1.2)
                    .fill(fillColor)
                    .frame(width: max(2, 16.5 * clampedFraction), height: 7)
                    .padding(.leading, 2.2)
            }

            RoundedRectangle(cornerRadius: 1)
                .fill(Color(hex: "#8D827E"))
                .frame(width: 2, height: 4.5)
        }
    }
}

/// Floating celebration popup shown briefly when the KODA device finishes connecting
/// (matches the HTML sheet's animated `Device connected` overlay).
struct DeviceConnectedOverlay: View {
    @Binding var isPresented: Bool

    @State private var rippleOne = false
    @State private var rippleTwo = false

    var body: some View {
        ZStack {
            if isPresented {
                RadialGradient(
                    colors: [
                        Color.black.opacity(0.32),
                        Color.black.opacity(0.76)
                    ],
                    center: .center,
                    startRadius: 30,
                    endRadius: 360
                )
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.25)) {
                        isPresented = false
                    }
                }
                .transition(.opacity)

                VStack(spacing: 22) {
                    ZStack {
                        Circle()
                            .stroke(KodaColors.deviceGreen.opacity(0.55), lineWidth: 1.5)
                            .frame(width: 104, height: 104)
                            .scaleEffect(rippleOne ? 2.3 : 0.8)
                            .opacity(rippleOne ? 0 : 0.7)

                        Circle()
                            .stroke(KodaColors.deviceGreen.opacity(0.55), lineWidth: 1.5)
                            .frame(width: 104, height: 104)
                            .scaleEffect(rippleTwo ? 2.3 : 0.8)
                            .opacity(rippleTwo ? 0 : 0.7)

                        Image("koda-device")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 104)
                            .shadow(color: .black.opacity(0.65), radius: 18, y: 12)
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .bold))
                        Text("Device connected")
                            .font(KodaFont.bold(13))
                    }
                    .foregroundStyle(KodaColors.deviceGreenBright)
                    .padding(.horizontal, 16)
                    .frame(height: 34)
                    .background(Color(hex: "#18181A").opacity(0.96))
                    .overlay(
                        Capsule().stroke(KodaColors.deviceGreen.opacity(0.45), lineWidth: 1)
                    )
                    .clipShape(Capsule())
                }
                .transition(.scale(scale: 0.78).combined(with: .opacity))
                .onAppear {
                    rippleOne = false
                    rippleTwo = false
                    withAnimation(.easeOut(duration: 1.9).repeatForever(autoreverses: false)) {
                        rippleOne = true
                    }
                    withAnimation(.easeOut(duration: 1.9).repeatForever(autoreverses: false).delay(0.95)) {
                        rippleTwo = true
                    }
                }
            }
        }
        .allowsHitTesting(isPresented)
        .animation(.spring(response: 0.42, dampingFraction: 0.74), value: isPresented)
    }
}
