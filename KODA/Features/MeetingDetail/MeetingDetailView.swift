import SwiftUI

/// Meeting Detail & Transcript screen — mirrors `app/(main)/meeting/[id].tsx`.
@MainActor
struct MeetingDetailView: View {
    let initialMeeting: Meeting
    let onBack: () -> Void

    @Environment(MeetingInvalidationStore.self) private var invalidation
    @Environment(ToastManager.self) private var toast

    @State private var meeting: Meeting
    @State private var transcript: [TranscriptBlock] = []
    @State private var isLoadingTranscript = true
    @State private var lastUpdated: Date?

    @State private var menuVisible = false
    @State private var editSheetVisible = false
    @State private var archiveModalVisible = false
    @State private var actionItemsSheetVisible = false

    @State private var chatDrawerState: KodaChatDrawer.DrawerState = .closed
    @State private var pendingChatPrompt: String?
    @State private var sendGlowPulse = false

    private let meetingsService = MeetingsService()

    init(meeting: Meeting, onBack: @escaping () -> Void) {
        self.initialMeeting = meeting
        self.onBack = onBack
        self._meeting = State(initialValue: meeting)
    }

    var body: some View {
        ZStack {
            KodaColors.backgroundMain.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top App Bar
                HStack(spacing: 8) {
                    Button {
                        Haptics.light()
                        onBack()
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(KodaColors.primaryPeach)
                            .frame(width: 40, height: 40)
                    }

                    Text(meeting.title)
                        .font(KodaFont.semiBold(18))
                        .foregroundStyle(KodaColors.onSurface)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)

                    Button {
                        menuVisible = true
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18, weight: .semibold))
                            .rotationEffect(.degrees(90))
                            .foregroundStyle(KodaColors.primaryPeach)
                            .frame(width: 40, height: 40)
                    }
                }
                .padding(.horizontal, 12)
                .frame(height: 60)
                .background(KodaColors.backgroundMain.opacity(0.95))
                .overlay(alignment: .bottom) {
                    Rectangle().fill(KodaColors.borderSubtle).frame(height: 1)
                }

                // Scrollable Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Meta Chips
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                metaChip {
                                    Image(systemName: "clock")
                                        .font(.system(size: 13))
                                    Text(DateUtils.formatDuration(meeting.durationSeconds))
                                }

                                metaChip {
                                    Image(systemName: "calendar")
                                        .font(.system(size: 13))
                                    Text(DateUtils.formatRelativeDay(meeting.parsedStartDate))
                                }

                                metaChip {
                                    participantAvatars
                                    Text("\(max(meeting.participantsCount, 1)) Voices")
                                }

                                metaChip {
                                    Image(systemName: "point.3.connected.trianglepath.dotted")
                                        .font(.system(size: 13))
                                    Text("\(meeting.integrations.count)")
                                }
                            }
                            .padding(.vertical, 4)
                        }

                        // KODA Intelligence Banner
                        Button {
                            Haptics.light()
                            actionItemsSheetVisible = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(KodaColors.brandOrange)

                                (
                                    Text("KODA found ")
                                        .foregroundColor(KodaColors.onSurface)
                                    + Text("\(meeting.pendingActionItems) action items")
                                        .foregroundColor(KodaColors.brandOrange)
                                        .fontWeight(.semibold)
                                    + Text(" — tap to review")
                                        .foregroundColor(KodaColors.onSurface)
                                )
                                .font(KodaFont.regular(14))
                                .multilineTextAlignment(.leading)

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(KodaColors.onSurfaceVariant)
                            }
                            .padding(16)
                            .background(KodaColors.brandOrange.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(KodaColors.brandOrange.opacity(0.22), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(KodaPressStyle(pressedScale: 0.985))
                        .padding(.top, 20)

                        // Polling indicator
                        TranscriptPollingIndicator(
                            isPolling: meeting.status == .recording,
                            lastUpdated: lastUpdated
                        )
                        .padding(.top, 12)

                        // Transcript Blocks
                        if isLoadingTranscript && transcript.isEmpty {
                            HStack {
                                Spacer()
                                KodaGeometricLoader()
                                Spacer()
                            }
                            .padding(.vertical, 52)
                        } else {
                            VStack(alignment: .leading, spacing: 28) {
                                ForEach(transcript) { block in
                                    TranscriptBlockView(block: block)
                                }
                            }
                            .padding(.top, 28)
                        }

                        Color.clear.frame(height: 124)
                    }
                    .padding(.horizontal, KodaSpacing.pageMargin)
                    .padding(.top, 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.always)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // Bottom fade gradient + Ask KODA floating pill
            if chatDrawerState == .closed {
                VStack(spacing: 0) {
                    Spacer()

                    ZStack(alignment: .bottom) {
                        LinearGradient(
                            colors: [.clear, KodaColors.backgroundMain.opacity(0.92), KodaColors.backgroundMain],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 120)
                        .allowsHitTesting(false)

                        Button {
                            Haptics.medium()
                            chatDrawerState = .peek
                        } label: {
                            HStack {
                                Text("Ask KODA...")
                                    .font(KodaFont.regular(14))
                                    .foregroundStyle(KodaColors.onSurfaceVariantDim)
                                Spacer()
                                ZStack {
                                    Circle()
                                        .fill(KodaColors.brandOrange)
                                        .frame(width: 40, height: 40)
                                        .scaleEffect(sendGlowPulse ? 1.32 : 1.0)
                                        .opacity(sendGlowPulse ? 0.18 : 0.45)

                                    Circle()
                                        .fill(KodaColors.brandOrange)
                                        .frame(width: 40, height: 40)

                                    Image(systemName: "paperplane.fill")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(.white)
                                }
                            }
                            .padding(.leading, 20)
                            .padding(.trailing, 10)
                            .padding(.vertical, 10)
                            .background(KodaColors.surfaceHigh)
                            .overlay(
                                Capsule().stroke(KodaColors.borderSubtle, lineWidth: 1)
                            )
                            .clipShape(Capsule())
                            .shadow(color: .black.opacity(0.45), radius: 20, y: 8)
                            .frame(maxWidth: 330)
                        }
                        .buttonStyle(KodaPressStyle(pressedScale: 0.97))
                        .padding(.bottom, 22)
                        .padding(.horizontal, KodaSpacing.pageMargin)
                    }
                }
            }

            // Ask KODA draggable bottom chat drawer
            KodaChatDrawer(
                drawerState: $chatDrawerState,
                meetingId: meeting.id,
                pendingPrompt: $pendingChatPrompt
            )

            // Overflow dropdown menu
            MeetingOptionsOverlay(
                isPresented: $menuVisible,
                onEdit: { editSheetVisible = true },
                onArchive: { archiveModalVisible = true }
            )

            // Archive confirmation modal
            WarningModal(
                isPresented: $archiveModalVisible,
                icon: "archivebox.fill",
                title: "Archive meeting?",
                bodyText: "\(meeting.title) will be hidden from your meetings list.",
                highlight: meeting.title,
                confirmLabel: "Archive"
            ) {
                try await meetingsService.archiveMeeting(id: meeting.id)
                invalidation.markDirty()
                toast.showSuccess("Meeting archived")
                onBack()
            }
        }
        .sheet(isPresented: $editSheetVisible) {
            EditMeetingSheet(
                initialTitle: meeting.title,
                initialSummary: meeting.summary
            ) { newTitle, newSummary in
                let updated = try await meetingsService.patchMeeting(
                    id: meeting.id,
                    title: newTitle,
                    summary: newSummary
                )
                meeting = updated
                invalidation.markDirty(meetingId: meeting.id)
                toast.showSuccess("Meeting updated")
            }
        }
        .sheet(isPresented: $actionItemsSheetVisible) {
            ActionItemsSheet(items: MockData.actionItems(for: meeting.id))
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                sendGlowPulse = true
            }
        }
        .task {
            await loadTranscript()
        }
    }

    private func metaChip<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 6, content: content)
            .font(KodaFont.medium(12))
            .foregroundStyle(KodaColors.onSurfaceVariant)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(KodaColors.surfaceLow)
            .overlay(Capsule().stroke(KodaColors.border, lineWidth: 1))
            .clipShape(Capsule())
    }

    private var participantAvatars: some View {
        let badges: [(String, Color, Color)] = [
            ("A", KodaColors.primaryPeach, .black),
            ("B", KodaColors.teal, .black),
            ("C", KodaColors.voiceBlue, .black),
            ("+1", KodaColors.surfaceHighest, KodaColors.onSurface)
        ]

        return HStack(spacing: -6) {
            ForEach(Array(badges.enumerated()), id: \.offset) { _, badge in
                Circle()
                    .fill(badge.1)
                    .frame(width: 18, height: 18)
                    .overlay(
                        Text(badge.0)
                            .font(KodaFont.bold(7))
                            .foregroundStyle(badge.2)
                    )
                    .overlay(
                        Circle().stroke(KodaColors.backgroundMain, lineWidth: 1.5)
                    )
            }
        }
    }

    private func loadTranscript() async {
        isLoadingTranscript = true
        do {
            async let freshMeeting = meetingsService.getMeeting(id: meeting.id)
            async let freshTranscript = meetingsService.getMeetingTranscript(id: meeting.id)
            meeting = try await freshMeeting
            transcript = try await freshTranscript
            lastUpdated = Date()
        } catch {
            toast.showError(error.localizedDescription)
        }
        isLoadingTranscript = false
    }
}

private struct TranscriptBlockView: View {
    let block: TranscriptBlock

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(block.voice.label.uppercased())
                    .font(KodaFont.semiBold(11))
                    .kerning(0.8)
                    .foregroundStyle(block.voice.color)
                Spacer()
                Text(block.time)
                    .font(KodaFont.medium(11))
                    .foregroundStyle(KodaColors.onSurfaceVariantDim)
            }

            formattedText
                .font(KodaFont.regular(14))
                .lineSpacing(5)
        }
        .padding(.leading, 16)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(block.voice.color)
                .frame(width: 2)
        }
    }

    private var formattedText: Text {
        block.runs.reduce(Text("")) { partial, run in
            if run.isAction == true {
                return partial
                    + Text("● ").font(KodaFont.bold(9)).foregroundColor(KodaColors.brandOrange)
                    + Text(run.text)
                        .font(KodaFont.medium(14))
                        .foregroundColor(KodaColors.onSurface)
                        .underline(true, color: KodaColors.brandOrange)
            } else {
                return partial + Text(run.text).foregroundColor(KodaColors.onSurface)
            }
        }
    }
}
