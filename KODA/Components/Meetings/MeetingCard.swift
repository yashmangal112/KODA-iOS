import SwiftUI

/// Single meeting card on the Home screen — mirrors `components/meetings/MeetingCard.tsx`.
@MainActor
struct MeetingCard: View {
    let meeting: Meeting
    let onTap: (Meeting) -> Void

    private var isArchived: Bool { meeting.status == .archived }
    private var isLive: Bool { meeting.status == .recording }
    private var accentColor: Color { meeting.isTeam ? KodaColors.brandOrange : KodaColors.teal }

    var body: some View {
        Button {
            Haptics.light()
            onTap(meeting)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                if isLive {
                    HStack(spacing: 5) {
                        StatusDot(size: 6, color: KodaColors.brandOrange, pulse: true)
                        Text("LIVE")
                            .font(KodaFont.medium(10))
                            .kerning(1.5)
                            .foregroundStyle(KodaColors.brandOrange)
                    }
                    .padding(.bottom, 8)
                }

                // Header row
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(meeting.title)
                            .font(KodaFont.medium(17))
                            .foregroundStyle(KodaColors.onSurface)
                            .lineLimit(1)
                            .multilineTextAlignment(.leading)

                        Text(meeting.dateLabel)
                            .font(KodaFont.regular(13))
                            .foregroundStyle(KodaColors.onSurfaceVariant)
                    }

                    Spacer(minLength: 4)

                    statusDots
                        .padding(.top, 4)
                }

                // Footer row
                HStack {
                    if !isArchived {
                        HStack(spacing: -6) {
                            ForEach(meeting.integrations) { integration in
                                IntegrationBadge(type: integration)
                            }
                        }
                        .padding(.leading, 6)
                    } else {
                        Text("ARCHIVED")
                            .font(KodaFont.medium(10))
                            .kerning(1.0)
                            .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(KodaColors.surfaceHighest)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: meeting.participantsCount > 2 ? "person.2.fill" : "person.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                        Text("\(meeting.participantsCount)")
                            .font(KodaFont.semiBold(12))
                            .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                    }
                }
                .padding(.top, 14)

                // Pending action items banner
                if meeting.pendingActionItems > 0 && !isArchived {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.circle")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(KodaColors.brandOrange)
                        Text("\(meeting.pendingActionItems) action item\(meeting.pendingActionItems > 1 ? "s" : "") pending")
                            .font(KodaFont.regular(12))
                            .foregroundStyle(KodaColors.brandOrange)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(KodaColors.brandOrange.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.top, 12)
                }
            }
            .padding(16)
            .padding(.leading, 4)
            .background(KodaColors.surfaceContainer)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(accentColor)
                    .frame(width: 4)
            }
            .overlay(
                RoundedRectangle(cornerRadius: KodaRadii.cardCompact)
                    .stroke(isLive ? KodaColors.brandOrange.opacity(0.28) : KodaColors.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: KodaRadii.cardCompact))
            .opacity(isArchived ? 0.62 : 1.0)
        }
        .buttonStyle(KodaPressStyle(pressedScale: 0.985))
    }

    @ViewBuilder
    private var statusDots: some View {
        HStack(spacing: 4) {
            switch meeting.status {
            case .recording:
                StatusDot(color: KodaColors.statusGreenDark, pulse: true)
                StatusDot(inactiveColor: KodaColors.statusRustDark.opacity(0.25), active: false)
            case .processing:
                StatusDot(color: KodaColors.statusGreenDark)
                StatusDot(color: KodaColors.statusRustDark, pulse: true)
            case .done:
                StatusDot(color: KodaColors.statusGreenDark)
                StatusDot(color: KodaColors.statusRustDark)
            case .archived:
                EmptyView()
            }
        }
    }
}

private struct IntegrationBadge: View {
    let type: IntegrationType

    var body: some View {
        ZStack {
            Circle()
                .fill(KodaColors.surfaceHighest)
                .frame(width: 24, height: 24)
                .overlay(
                    Circle().stroke(KodaColors.backgroundMain, lineWidth: 2)
                )

            Image(systemName: type.systemIcon)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(type.accentColor)
        }
    }
}
