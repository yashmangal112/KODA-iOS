import SwiftUI

/// Reusable confirmation modal for destructive actions — mirrors `helper/WarningModal.js`.
/// Usage: Archive meeting, reset device, sign out, etc.
struct WarningModal: View {
    @Binding var isPresented: Bool
    var icon: String = "exclamationmark.triangle.fill"
    var iconColor: Color = KodaColors.errorSoft
    let title: String
    let bodyText: String
    var highlight: String? = nil
    var confirmLabel: String = "Confirm"
    var cancelLabel: String = "Cancel"
    let onConfirm: () async throws -> Void

    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            if isPresented {
                Color.black.opacity(0.58)
                    .ignoresSafeArea()
                    .onTapGesture {
                        if !isLoading { dismiss() }
                    }
                    .transition(.opacity)

                VStack(spacing: 12) {
                    // Icon ring
                    ZStack {
                        Circle()
                            .fill(iconColor.opacity(0.10))
                            .overlay(
                                Circle().stroke(iconColor.opacity(0.28), lineWidth: 1)
                            )
                            .frame(width: 60, height: 60)

                        Image(systemName: icon)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(iconColor)
                    }
                    .padding(.bottom, 4)

                    Text(title)
                        .font(KodaFont.bold(18))
                        .foregroundStyle(KodaColors.onSurface)
                        .multilineTextAlignment(.center)

                    formattedBody
                        .font(KodaFont.regular(14))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)

                    if let errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.circle")
                                .font(.system(size: 14))
                                .foregroundStyle(KodaColors.errorSoft)
                            Text(errorMessage)
                                .font(KodaFont.regular(13))
                                .foregroundStyle(KodaColors.errorSoft)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(KodaColors.errorSoft.opacity(0.10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(KodaColors.errorSoft.opacity(0.25), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    HStack(spacing: 10) {
                        Button {
                            dismiss()
                        } label: {
                            Text(cancelLabel)
                                .font(KodaFont.semiBold(14))
                                .foregroundStyle(KodaColors.onSurface)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(KodaColors.surfaceHigh)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(KodaColors.border, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .disabled(isLoading)
                        .opacity(isLoading ? 0.5 : 1)

                        Button {
                            Task { await performConfirm() }
                        } label: {
                            Group {
                                if isLoading {
                                    ProgressView()
                                        .tint(iconColor)
                                } else {
                                    Text(confirmLabel)
                                        .font(KodaFont.bold(14))
                                        .foregroundStyle(iconColor)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(iconColor.opacity(0.12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(iconColor.opacity(0.32), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .disabled(isLoading)
                    }
                    .padding(.top, 8)
                }
                .padding(24)
                .background(KodaColors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(KodaColors.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: .black.opacity(0.5), radius: 28, y: 12)
                .padding(.horizontal, 32)
                .transition(.scale(scale: 0.88).combined(with: .opacity))
            }
        }
        .allowsHitTesting(isPresented)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: isPresented)
        .onChange(of: isPresented) { _, newValue in
            if newValue { errorMessage = nil }
        }
    }

    @ViewBuilder
    private var formattedBody: some View {
        if let highlight, let range = bodyText.range(of: highlight) {
            let prefix = String(bodyText[..<range.lowerBound])
            let suffix = String(bodyText[range.upperBound...])
            Text("\(prefix)\"\(highlight)\"\(suffix)")
                .foregroundStyle(KodaColors.onSurfaceVariantSoft)
        } else {
            Text(bodyText)
                .foregroundStyle(KodaColors.onSurfaceVariantSoft)
        }
    }

    private func performConfirm() async {
        isLoading = true
        errorMessage = nil
        do {
            try await onConfirm()
            Haptics.success()
            dismiss()
        } catch {
            Haptics.error()
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func dismiss() {
        isPresented = false
    }
}

/// Tactile press-scale button style used across KODA CTAs.
struct KodaPressStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.96

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
