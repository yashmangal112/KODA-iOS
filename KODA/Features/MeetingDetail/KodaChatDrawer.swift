import SwiftUI
import Combine

/// Draggable bottom chat drawer ("Ask KODA") — mirrors `components/meetings/KodaChatDrawer.tsx`.
@MainActor
struct KodaChatDrawer: View {
    enum DrawerState: Equatable {
        case closed
        case peek
        case expanded
    }

    @Binding var drawerState: DrawerState
    let meetingId: String
    @Binding var pendingPrompt: String?

    @Environment(ToastManager.self) private var toast

    @State private var messages: [ChatMessage] = []
    @State private var inputText = ""
    @State private var isTyping = false
    @State private var dragOffset: CGFloat = 0
    @FocusState private var isInputFocused: Bool

    private let meetingsService = MeetingsService()

    private let suggestedPrompts = [
        "Summarise this meeting",
        "List all action items",
        "Who owns what task?",
        "What decisions were made?"
    ]

    var body: some View {
        GeometryReader { proxy in
            let screenH = proxy.size.height
            let peekH = screenH * 0.54
            let expandedH = screenH * 0.88
            let baseHeight: CGFloat = {
                switch drawerState {
                case .closed: return 0
                case .peek: return peekH
                case .expanded: return expandedH
                }
            }()
            let currentHeight = max(0, min(expandedH, baseHeight - dragOffset))

            ZStack(alignment: .bottom) {
                // Scrim
                if drawerState != .closed {
                    Color.black.opacity(0.42)
                        .ignoresSafeArea()
                        .onTapGesture { close() }
                        .transition(.opacity)
                }

                // Drawer sheet
                if drawerState != .closed || dragOffset != 0 {
                    VStack(spacing: 0) {
                        // Drag handle
                        VStack {
                            Capsule()
                                .fill(Color.white.opacity(0.20))
                                .frame(width: 38, height: 4)
                                .padding(.top, 10)
                                .padding(.bottom, 6)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .gesture(dragGesture(currentHeight: currentHeight, peekH: peekH))

                        // Header
                        HStack {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(KodaColors.brandOrange)
                                Text("KODA Intelligence")
                                    .font(KodaFont.semiBold(14))
                                    .foregroundStyle(KodaColors.onSurface)
                            }
                            Spacer()
                            Button {
                                close()
                            } label: {
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(KodaColors.primaryPeach)
                                    .frame(width: 32, height: 32)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1)
                        }

                        // Messages scroll area
                        ScrollViewReader { scrollProxy in
                            ScrollView(showsIndicators: false) {
                                VStack(spacing: 16) {
                                    if messages.isEmpty && !isTyping {
                                        emptyState
                                    } else {
                                        ForEach(messages) { message in
                                            ChatBubbleRow(message: message)
                                                .id(message.id)
                                        }
                                    }

                                    if isTyping {
                                        ChatTypingIndicator()
                                            .id("typing")
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 16)
                            }
                            .onChange(of: messages.count) { _, _ in
                                withAnimation {
                                    scrollProxy.scrollTo(messages.last?.id, anchor: .bottom)
                                }
                            }
                            .onChange(of: isTyping) { _, typing in
                                if typing {
                                    withAnimation {
                                        scrollProxy.scrollTo("typing", anchor: .bottom)
                                    }
                                }
                            }
                        }

                        // Input row
                        HStack(spacing: 10) {
                            TextField(
                                "",
                                text: $inputText,
                                prompt: Text("Ask about this meeting...")
                                    .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                            )
                            .font(KodaFont.regular(14))
                            .foregroundStyle(KodaColors.onSurface)
                            .tint(KodaColors.brandOrange)
                            .padding(.horizontal, 16)
                            .frame(height: 42)
                            .background(KodaColors.surfaceHigh)
                            .overlay(
                                Capsule().stroke(Color.white.opacity(0.07), lineWidth: 1)
                            )
                            .clipShape(Capsule())
                            .focused($isInputFocused)
                            .submitLabel(.send)
                            .onSubmit {
                                send(inputText)
                            }
                            .onChange(of: isInputFocused) { _, focused in
                                if focused && drawerState == .peek {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                        drawerState = .expanded
                                    }
                                }
                            }

                            Button {
                                send(inputText)
                            } label: {
                                let enabled = !inputText.trimmingCharacters(in: .whitespaces).isEmpty
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(enabled ? Color.white : KodaColors.onSurfaceVariantSoft)
                                    .frame(width: 42, height: 42)
                                    .background(enabled ? KodaColors.brandOrange : KodaColors.surfaceHigh)
                                    .clipShape(Circle())
                                    .shadow(color: enabled ? KodaColors.brandOrange.opacity(0.4) : .clear, radius: 8)
                            }
                            .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(KodaColors.surface)
                        .overlay(alignment: .top) {
                            Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1)
                        }
                    }
                    .frame(height: currentHeight)
                    .frame(maxWidth: .infinity)
                    .background(KodaColors.surface)
                    .clipShape(
                        UnevenRoundedRectangle(
                            topLeadingRadius: 22,
                            topTrailingRadius: 22
                        )
                    )
                    .overlay(
                        UnevenRoundedRectangle(
                            topLeadingRadius: 22,
                            topTrailingRadius: 22
                        )
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .transition(.move(edge: .bottom))
                }
            }
            .animation(.spring(response: 0.36, dampingFraction: 0.84), value: drawerState)
        }
        .allowsHitTesting(drawerState != .closed)
        .onChange(of: pendingPrompt) { _, newValue in
            guard let prompt = newValue, !prompt.isEmpty else { return }
            pendingPrompt = nil
            send(prompt)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.system(size: 26))
                .foregroundStyle(KodaColors.brandOrange.opacity(0.45))
                .padding(.top, 12)

            Text("Ask KODA anything")
                .font(KodaFont.semiBold(16))
                .foregroundStyle(KodaColors.onSurface)

            Text("About this meeting")
                .font(KodaFont.regular(13))
                .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                .padding(.bottom, 8)

            VStack(spacing: 8) {
                ForEach(suggestedPrompts, id: \.self) { prompt in
                    Button {
                        Haptics.light()
                        send(prompt)
                    } label: {
                        Text(prompt)
                            .font(KodaFont.medium(13))
                            .foregroundStyle(KodaColors.onSurface)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(KodaColors.brandOrange.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(KodaColors.brandOrange.opacity(0.22), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(KodaPressStyle(pressedScale: 0.98))
                }
            }
        }
    }

    private func dragGesture(currentHeight: CGFloat, peekH: CGFloat) -> some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation.height
            }
            .onEnded { value in
                let projected = currentHeight - value.predictedEndTranslation.height * 0.25
                withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                    if projected > peekH + 70 || value.translation.height < -90 {
                        drawerState = .expanded
                    } else if projected < peekH - 110 || value.translation.height > 120 {
                        isInputFocused = false
                        drawerState = .closed
                    } else {
                        drawerState = .peek
                    }
                    dragOffset = 0
                }
            }
    }

    private func close() {
        isInputFocused = false
        withAnimation(.spring(response: 0.34, dampingFraction: 0.85)) {
            drawerState = .closed
        }
    }

    private func send(_ rawText: String) {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if drawerState == .closed {
            drawerState = .peek
        }

        let userMessage = ChatMessage(
            id: UUID().uuidString,
            role: .user,
            text: trimmed,
            timestamp: DateUtils.clockString()
        )
        messages.append(userMessage)
        inputText = ""
        isTyping = true
        Haptics.light()

        Task {
            do {
                let reply = try await meetingsService.askMeeting(id: meetingId, question: trimmed)
                isTyping = false
                messages.append(
                    ChatMessage(
                        id: UUID().uuidString,
                        role: .koda,
                        text: reply,
                        timestamp: DateUtils.clockString()
                    )
                )
                Haptics.selection()
            } catch {
                isTyping = false
                toast.showError(error.localizedDescription)
            }
        }
    }
}

private struct ChatBubbleRow: View {
    let message: ChatMessage

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isUser {
                Spacer(minLength: 48)
            } else {
                ZStack {
                    Circle()
                        .fill(KodaColors.brandOrange.opacity(0.16))
                        .overlay(
                            Circle().stroke(KodaColors.brandOrange.opacity(0.32), lineWidth: 1)
                        )
                        .frame(width: 26, height: 26)
                    Text("K")
                        .font(KodaFont.bold(11))
                        .foregroundStyle(KodaColors.brandOrange)
                }
            }

            VStack(alignment: .trailing, spacing: 4) {
                Text(message.text)
                    .font(KodaFont.regular(14))
                    .foregroundStyle(isUser ? .white : KodaColors.onSurface)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(message.timestamp)
                    .font(KodaFont.regular(10))
                    .foregroundStyle(isUser ? Color.white.opacity(0.6) : KodaColors.onSurfaceVariantSoft)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isUser ? KodaColors.brandOrange : KodaColors.surfaceHigh)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isUser ? .clear : Color.white.opacity(0.07), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))

            if !isUser {
                Spacer(minLength: 42)
            }
        }
    }
}

private struct ChatTypingIndicator: View {
    @State private var active = 0
    private let timer = Timer.publish(every: 0.28, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ZStack {
                Circle()
                    .fill(KodaColors.brandOrange.opacity(0.16))
                    .overlay(Circle().stroke(KodaColors.brandOrange.opacity(0.32), lineWidth: 1))
                    .frame(width: 26, height: 26)
                Text("K")
                    .font(KodaFont.bold(11))
                    .foregroundStyle(KodaColors.brandOrange)
            }

            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(KodaColors.onSurfaceVariantSoft)
                        .frame(width: 6, height: 6)
                        .opacity(active == index ? 1.0 : 0.35)
                        .offset(y: active == index ? -4 : 0)
                        .animation(.easeInOut(duration: 0.25), value: active)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(KodaColors.surfaceHigh)
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Spacer()
        }
        .onReceive(timer) { _ in
            active = (active + 1) % 3
        }
    }
}
