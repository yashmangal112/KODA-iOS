import SwiftUI
import Combine

/// Meeting card matching the HTML home sheet:
/// - 5pt vibrant left edge bar (`#FF5C3A` ONLY for live; blue/emerald/purple/pink/gold for others)
/// - Soft left-edge radial tint wash
/// - Horizontal shimmer sweep on LIVE cards
/// - Top status pill (`LIVE` pulsing coral / `ENDED` subtle outline)
/// - Monospaced timestamp (live ticking `MM:SS` timer when recording!)
/// - Overlapping speaker voice circles (`A`, `B`, `C`) + `X voices`
/// - Right action pill (`✓ N action items`, `● Actions pending`, or `No action items`)
struct MeetingCard: View {
    let meeting: Meeting
    let onTap: (Meeting) -> Void

    @State private var shimmerProgress: CGFloat = -160
    @State private var liveElapsed: Int = 0
    @State private var liveDotDim = false
    @State private var pendingDotDim = false

    private let timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    private var isLive: Bool { meeting.status == .recording }
    private var isArchived: Bool { meeting.status == .archived }
    private var edgeColor: Color { meeting.edgeColor }

    private var displayedWhenLabel: String {
        if isLive {
            let total = meeting.durationSeconds + liveElapsed
            let mins = total / 60
            let secs = total % 60
            let datePrefix = DateUtils.formatRelativeDay(meeting.parsedStartDate)
            let timePart = meeting.parsedStartDate.map { DateUtils.clockString($0) } ?? ""
            return String(format: "%@, %@ · %02d:%02d", datePrefix, timePart, mins, secs)
        }
        return meeting.dateLabel
    }

    var body: some View {
        Button {
            Haptics.light()
            onTap(meeting)
        } label: {
            ZStack(alignment: .leading) {
                // Soft edge color wash inside card
                if isLive {
                    // Animated orange shimmer sweep for LIVE meetings
                    LinearGradient(
                        colors: [
                            KodaColors.brandOrange.opacity(0.0),
                            KodaColors.brandOrange.opacity(0.14),
                            KodaColors.brandOrange.opacity(0.0)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: 140)
                    .offset(x: shimmerProgress)
                    .allowsHitTesting(false)
                } else {
                    LinearGradient(
                        colors: [edgeColor.opacity(0.12), edgeColor.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: 72)
                    .allowsHitTesting(false)
                }

                // Card content
                VStack(alignment: .leading, spacing: 0) {
                    // Row 1: Title + Status Pill
                    HStack(alignment: .top, spacing: 10) {
                        Text(meeting.title)
                            .font(KodaFont.bold(17))
                            .foregroundStyle(KodaColors.onSurface)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .padding(.top, 1)

                        Spacer(minLength: 4)

                        statusPill
                    }

                    // Row 2: Timestamp / Live duration
                    Text(displayedWhenLabel)
                        .font(KodaFont.regular(13))
                        .foregroundStyle(KodaColors.muted)
                        .monospacedDigit()
                        .padding(.top, 6)

                    // Row 3: Voice avatar stack + action status pill
                    HStack(spacing: 8) {
                        HStack(spacing: 9) {
                            voiceAvatarStack
                            Text("\(max(meeting.participantsCount, 1)) \(meeting.participantsCount == 1 ? "voice" : "voices")")
                                .font(KodaFont.regular(12.5))
                                .foregroundStyle(KodaColors.muted)
                        }

                        Spacer(minLength: 6)

                        if !isLive {
                            actionStatusPill
                        }
                    }
                    .padding(.top, 13)
                }
                .padding(.leading, 22)
                .padding(.trailing, 16)
                .padding(.top, 16)
                .padding(.bottom, 14)

                // 5pt solid left accent bar
                Rectangle()
                    .fill(edgeColor)
                    .frame(width: 5)
                    .frame(maxHeight: .infinity)
            }
            .background(KodaColors.card)
            .clipShape(RoundedRectangle(cornerRadius: KodaRadii.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: KodaRadii.card, style: .continuous)
                    .stroke(
                        isLive ? KodaColors.brandOrange.opacity(0.42) : KodaColors.border,
                        lineWidth: 1
                    )
            )
            .shadow(
                color: isLive ? KodaColors.brandOrange.opacity(0.14) : .clear,
                radius: 18,
                y: 4
            )
            .opacity(isArchived ? 0.6 : 1.0)
        }
        .buttonStyle(KodaPressStyle(pressedScale: 0.985))
        .onAppear {
            if isLive {
                withAnimation(.easeInOut(duration: 3.6).repeatForever(autoreverses: false).delay(0.6)) {
                    shimmerProgress = 420
                }
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    liveDotDim = true
                }
            }
            if meeting.actionsPendingExtraction {
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                    pendingDotDim = true
                }
            }
        }
        .onReceive(timer) { _ in
            if isLive {
                liveElapsed += 1
            }
        }
    }

    @ViewBuilder
    private var statusPill: some View {
        if isLive {
            HStack(spacing: 6) {
                Circle()
                    .fill(KodaColors.liveCoral)
                    .frame(width: 7, height: 7)
                    .opacity(liveDotDim ? 0.25 : 1.0)
                    .shadow(color: KodaColors.liveCoral, radius: 4)
                Text("LIVE")
                    .font(KodaFont.bold(10.5))
                    .kerning(0.6)
                    .foregroundStyle(KodaColors.liveCoral)
            }
            .padding(.horizontal, 10)
            .frame(height: 25)
            .background(KodaColors.brandOrange.opacity(0.12))
            .overlay(
                Capsule().stroke(KodaColors.brandOrange.opacity(0.42), lineWidth: 1)
            )
            .clipShape(Capsule())
        } else if isArchived {
            Text("ARCHIVED")
                .font(KodaFont.bold(10.5))
                .kerning(0.6)
                .foregroundStyle(KodaColors.onSurfaceVariantDim)
                .padding(.horizontal, 10)
                .frame(height: 25)
                .overlay(
                    Capsule().stroke(Color(hex: "#303034"), lineWidth: 1)
                )
        } else {
            Text("ENDED")
                .font(KodaFont.bold(10.5))
                .kerning(0.6)
                .foregroundStyle(KodaColors.onSurfaceVariantDim)
                .padding(.horizontal, 10)
                .frame(height: 25)
                .overlay(
                    Capsule().stroke(Color(hex: "#303034"), lineWidth: 1)
                )
        }
    }

    private var voiceAvatarStack: some View {
        let count = min(max(meeting.participantsCount, 1), 3)
        let letters = ["A", "B", "C"]
        let colors = KodaColors.voiceAvatarColors

        return HStack(spacing: -7) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(colors[index % colors.count])
                    .frame(width: 24, height: 24)
                    .overlay(
                        Text(letters[index])
                            .font(KodaFont.bold(10))
                            .foregroundStyle(.white)
                    )
                    .overlay(
                        Circle().stroke(KodaColors.card, lineWidth: 2)
                    )
            }
        }
    }

    @ViewBuilder
    private var actionStatusPill: some View {
        if meeting.actionsPendingExtraction || meeting.status == .processing {
            HStack(spacing: 6) {
                Circle()
                    .fill(KodaColors.amber)
                    .frame(width: 7, height: 7)
                    .opacity(pendingDotDim ? 0.25 : 1.0)
                Text("Actions pending")
                    .font(KodaFont.bold(11.5))
                    .foregroundStyle(KodaColors.amber)
            }
            .padding(.horizontal, 10)
            .frame(height: 25)
            .background(KodaColors.amber.opacity(0.10))
            .overlay(
                Capsule().stroke(KodaColors.amber.opacity(0.40), lineWidth: 1)
            )
            .clipShape(Capsule())
        } else if meeting.totalActionItems > 0 {
            HStack(spacing: 5) {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(KodaColors.deviceGreenBright)
                Text("\(meeting.totalActionItems) action \(meeting.totalActionItems == 1 ? "item" : "items")")
                    .font(KodaFont.bold(11.5))
                    .foregroundStyle(KodaColors.deviceGreenBright)
            }
            .padding(.horizontal, 10)
            .frame(height: 25)
            .background(KodaColors.deviceGreen.opacity(0.11))
            .overlay(
                Capsule().stroke(KodaColors.deviceGreen.opacity(0.35), lineWidth: 1)
            )
            .clipShape(Capsule())
        } else {
            Text("No action items")
                .font(KodaFont.bold(11.5))
                .foregroundStyle(KodaColors.onSurfaceVariantDim)
                .padding(.horizontal, 10)
                .frame(height: 25)
                .overlay(
                    Capsule().stroke(Color(hex: "#303034"), lineWidth: 1)
                )
        }
    }
}
