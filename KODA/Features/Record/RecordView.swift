import SwiftUI
import Combine

/// Personal Recording tab — Android currently has a placeholder (`record.tsx`).
/// This Phase 1 iOS version provides a clean, interactive mock recording studio
/// ready to wire to `AVAudioRecorder` + `RecordingsService.uploadPersonalRecording` in Phase 2.
@MainActor
struct RecordView: View {
    @Environment(ToastManager.self) private var toast

    @State private var isRecording = false
    @State private var elapsedSeconds = 0
    @State private var pulse = false

    private let timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    private var formattedTime: String {
        let mins = elapsedSeconds / 60
        let secs = elapsedSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var body: some View {
        ZStack {
            CinematicBackground()

            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Text("Personal Recording")
                        .font(KodaFont.bold(24))
                        .foregroundStyle(KodaColors.onSurface)

                    Text("No KODA device needed · Phase 1 preview")
                        .font(KodaFont.regular(13))
                        .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                }
                .padding(.top, 52)

                Spacer()

                // Pulsing mic ring
                ZStack {
                    if isRecording {
                        SplashRippleRings(ringSize: 150, maxScale: 1.85, peakOpacity: 0.42, lineWidth: 1.8)
                    } else {
                        Circle()
                            .stroke(KodaColors.brandOrange.opacity(0.2), lineWidth: 1.5)
                            .frame(width: 170, height: 170)
                    }

                    Button {
                        toggleRecording()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isRecording ? KodaColors.danger : KodaColors.brandOrange)
                                .frame(width: 120, height: 120)
                                .shadow(
                                    color: (isRecording ? KodaColors.danger : KodaColors.brandOrange).opacity(0.42),
                                    radius: pulse ? 28 : 16
                                )

                            Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                                .font(.system(size: 40, weight: .semibold))
                                .foregroundStyle(isRecording ? .white : KodaColors.orangeDark)
                        }
                    }
                    .buttonStyle(KodaPressStyle(pressedScale: 0.93))
                }
                .frame(height: 220)

                VStack(spacing: 8) {
                    Text(formattedTime)
                        .font(.system(size: 36, weight: .semibold, design: .monospaced))
                        .foregroundStyle(KodaColors.onSurface)

                    Text(isRecording ? "Recording in progress (Simulated)" : "Tap mic to start recording")
                        .font(KodaFont.medium(14))
                        .foregroundStyle(isRecording ? KodaColors.brandOrange : KodaColors.onSurfaceVariantSoft)
                }

                Spacer()
                Color.clear.frame(height: 110)
            }
            .padding(.horizontal, KodaSpacing.pageMargin)
        }
        .onReceive(timer) { _ in
            if isRecording {
                elapsedSeconds += 1
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    private func toggleRecording() {
        Haptics.medium()
        if isRecording {
            isRecording = false
            toast.showSuccess("Saved \(formattedTime) note (Mock — wire AVAudioRecorder in Phase 2)")
            elapsedSeconds = 0
        } else {
            elapsedSeconds = 0
            isRecording = true
        }
    }
}
