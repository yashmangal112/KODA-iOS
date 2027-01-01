import SwiftUI

/// Two-tone KODA wordmark (`KOD` + orange `A`) — mirrors `components/KodaWordmark.tsx`.
struct KodaWordmark: View {
    var kodColor: Color = KodaColors.white
    var fontSize: CGFloat = 28
    var letterSpacing: CGFloat = 4.2
    var scale: CGFloat = 1.0

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("KOD")
                .foregroundStyle(kodColor)
            Text("A")
                .foregroundStyle(KodaColors.brandOrange)
        }
        .font(KodaFont.bold(fontSize))
        .kerning(letterSpacing)
        .scaleEffect(scale)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("KODA")
    }
}
