import SwiftUI
import Observation

/// Global toast notification queue — mirrors `contexts/ToastContext.tsx`.
@Observable
@MainActor
final class ToastManager {
    enum ToastType {
        case success
        case error
        case info

        var backgroundColor: Color {
            switch self {
            case .success: KodaColors.success
            case .error: KodaColors.danger
            case .info: KodaColors.surfaceHighest
            }
        }

        var icon: String {
            switch self {
            case .success: "checkmark.circle.fill"
            case .error: "exclamationmark.triangle.fill"
            case .info: "info.circle.fill"
            }
        }
    }

    struct ToastMessage: Identifiable, Equatable {
        let id = UUID()
        let message: String
        let type: ToastType
    }

    var currentToast: ToastMessage?
    private var dismissTask: Task<Void, Never>?

    func showSuccess(_ message: String) {
        Haptics.success()
        show(message, type: .success)
    }

    func showError(_ message: String) {
        Haptics.error()
        show(message, type: .error)
    }

    func showInfo(_ message: String) {
        Haptics.light()
        show(message, type: .info)
    }

    func showNetworkError() {
        showError("Check your connection")
    }

    func dismiss() {
        dismissTask?.cancel()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            currentToast = nil
        }
    }

    private func show(_ message: String, type: ToastType) {
        dismissTask?.cancel()
        let toast = ToastMessage(message: message, type: type)

        withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) {
            currentToast = toast
        }

        dismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            guard !Task.isCancelled else { return }
            if self?.currentToast?.id == toast.id {
                self?.dismiss()
            }
        }
    }
}

struct ToastBannerView: View {
    let toast: ToastManager.ToastMessage
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: toast.type.icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)

            Text(toast.message)
                .font(KodaFont.medium(14))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)

            Spacer(minLength: 0)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(toast.type.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: KodaRadii.button, style: .continuous))
        .shadow(color: .black.opacity(0.35), radius: 14, x: 0, y: 6)
        .padding(.horizontal, 16)
        .onTapGesture(perform: onDismiss)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
