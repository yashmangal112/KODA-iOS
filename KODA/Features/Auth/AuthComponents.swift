import SwiftUI

/// Reusable auth form inputs, dividers, and social buttons shared by Login & Register.
struct KodaTextField<Trailing: View>: View {
    let label: String
    var uppercaseLabel: Bool = false
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .never
    var isFocused: Bool = false
    var fieldError: String? = nil
    var focusBorderColor: Color = Color.white.opacity(0.2)
    @ViewBuilder var trailing: () -> Trailing

    init(
        label: String,
        uppercaseLabel: Bool = false,
        placeholder: String,
        text: Binding<String>,
        isSecure: Bool = false,
        keyboardType: UIKeyboardType = .default,
        autocapitalization: TextInputAutocapitalization = .never,
        isFocused: Bool = false,
        fieldError: String? = nil,
        focusBorderColor: Color = Color.white.opacity(0.2),
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }
    ) {
        self.label = label
        self.uppercaseLabel = uppercaseLabel
        self.placeholder = placeholder
        self._text = text
        self.isSecure = isSecure
        self.keyboardType = keyboardType
        self.autocapitalization = autocapitalization
        self.isFocused = isFocused
        self.fieldError = fieldError
        self.focusBorderColor = focusBorderColor
        self.trailing = trailing
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(uppercaseLabel ? label.uppercased() : label)
                .font(KodaFont.medium(uppercaseLabel ? 11 : 12))
                .kerning(uppercaseLabel ? 1.5 : 0.5)
                .foregroundStyle(isFocused && uppercaseLabel ? KodaColors.orangeLight : Color(hex: "#E3BEB6").opacity(0.65))
                .padding(.leading, 4)
                .animation(.easeInOut(duration: 0.18), value: isFocused)

            HStack(spacing: 8) {
                Group {
                    if isSecure {
                        SecureField("", text: $text, prompt: Text(placeholder).foregroundStyle(Color(hex: "#E3BEB6").opacity(0.25)))
                    } else {
                        TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Color(hex: "#E3BEB6").opacity(0.25)))
                            .keyboardType(keyboardType)
                            .textInputAutocapitalization(autocapitalization)
                            .autocorrectionDisabled()
                    }
                }
                .font(KodaFont.regular(15))
                .foregroundStyle(.white)
                .tint(KodaColors.brandOrange)

                trailing()
            }
            .padding(.horizontal, KodaSpacing.md)
            .frame(height: KodaLayout.inputHeight)
            .background(isFocused ? KodaColors.surfaceContainer : KodaColors.surfaceLow)
            .overlay(
                RoundedRectangle(cornerRadius: KodaRadii.input)
                    .stroke(fieldError != nil ? KodaColors.danger : (isFocused ? focusBorderColor : KodaColors.border), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: KodaRadii.input))
            .shadow(color: isFocused && uppercaseLabel ? KodaColors.brandOrange.opacity(0.18) : .clear, radius: 10)
            .animation(.easeInOut(duration: 0.18), value: isFocused)

            if let fieldError {
                Text(fieldError)
                    .font(KodaFont.regular(12))
                    .foregroundStyle(KodaColors.danger)
                    .padding(.leading, 4)
            }
        }
    }
}

struct OrDividerView: View {
    let label: String

    var body: some View {
        HStack(spacing: 12) {
            Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1)
            Text(label)
                .font(KodaFont.medium(11))
                .kerning(2)
                .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.32))
                .fixedSize()
            Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1)
        }
    }
}

struct SocialAuthButton: View {
    enum Logo {
        case google
        case microsoft
    }

    let label: String
    var isPill: Bool = false
    var disabled: Bool = false
    let logo: Logo
    let action: () -> Void

    var body: some View {
        Button(action: {
            Haptics.light()
            action()
        }) {
            HStack(spacing: 10) {
                logoView
                Text(label)
                    .font(KodaFont.medium(15))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: isPill ? 52 : 56)
            .background(isPill ? KodaColors.surfaceLow : KodaColors.surfaceContainer)
            .overlay(
                RoundedRectangle(cornerRadius: isPill ? KodaRadii.pill : KodaRadii.input)
                    .stroke(KodaColors.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: isPill ? KodaRadii.pill : KodaRadii.input))
            .opacity(disabled ? 0.6 : 1)
        }
        .buttonStyle(KodaPressStyle(pressedScale: 0.97))
        .disabled(disabled)
    }

    @ViewBuilder
    private var logoView: some View {
        switch logo {
        case .google:
            Text("G")
                .font(KodaFont.bold(16))
                .foregroundStyle(Color(hex: "#4285F4"))
                .frame(width: 22, height: 22)
        case .microsoft:
            VStack(spacing: 2) {
                HStack(spacing: 2) {
                    Rectangle().fill(Color(hex: "#F25022")).frame(width: 7.5, height: 7.5)
                    Rectangle().fill(Color(hex: "#7FBA00")).frame(width: 7.5, height: 7.5)
                }
                HStack(spacing: 2) {
                    Rectangle().fill(Color(hex: "#00A4EF")).frame(width: 7.5, height: 7.5)
                    Rectangle().fill(Color(hex: "#FFB900")).frame(width: 7.5, height: 7.5)
                }
            }
            .frame(width: 22, height: 22)
        }
    }
}
