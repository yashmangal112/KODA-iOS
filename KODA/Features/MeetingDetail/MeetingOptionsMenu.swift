import SwiftUI

/// Anchored overflow menu + Edit meeting sheet — mirrors `components/meetings/MeetingOptionsMenu.tsx`.
struct MeetingOptionsOverlay: View {
    @Binding var isPresented: Bool
    let onEdit: () -> Void
    let onArchive: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if isPresented {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeOut(duration: 0.16)) {
                            isPresented = false
                        }
                    }
                    .transition(.opacity)

                VStack(spacing: 0) {
                    optionRow(
                        icon: "pencil",
                        label: "Edit meeting",
                        sublabel: "Update title or summary",
                        color: KodaColors.onSurface,
                        disabled: false
                    ) {
                        isPresented = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                            onEdit()
                        }
                    }

                    Divider().background(KodaColors.border).padding(.horizontal, 14)

                    optionRow(
                        icon: "square.and.arrow.up",
                        label: "Export",
                        sublabel: "Coming soon",
                        color: KodaColors.onSurfaceVariantSoft,
                        disabled: true,
                        badge: "SOON"
                    ) {}

                    Divider().background(KodaColors.border).padding(.horizontal, 14)

                    optionRow(
                        icon: "archivebox",
                        label: "Archive",
                        sublabel: "Hide from meetings list",
                        color: KodaColors.errorSoft,
                        disabled: false
                    ) {
                        isPresented = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                            onArchive()
                        }
                    }
                }
                .frame(width: 236)
                .background(KodaColors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(KodaColors.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: .black.opacity(0.45), radius: 20, y: 8)
                .padding(.top, 56)
                .padding(.trailing, 16)
                .transition(.scale(scale: 0.85, anchor: .topTrailing).combined(with: .opacity))
            }
        }
        .allowsHitTesting(isPresented)
        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isPresented)
    }

    private func optionRow(
        icon: String,
        label: String,
        sublabel: String,
        color: Color,
        disabled: Bool,
        badge: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.10))
                        .frame(width: 34, height: 34)
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(KodaFont.semiBold(14))
                        .foregroundStyle(color)
                    Text(sublabel)
                        .font(KodaFont.regular(11))
                        .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                }

                Spacer(minLength: 4)

                if let badge {
                    Text(badge)
                        .font(KodaFont.bold(9))
                        .kerning(1)
                        .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(KodaColors.onSurfaceVariantSoft.opacity(0.16))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .opacity(disabled ? 0.48 : 1.0)
        }
        .disabled(disabled)
    }
}

struct EditMeetingSheet: View {
    @Environment(\.dismiss) private var dismiss

    let initialTitle: String
    let initialSummary: String
    let onSave: (String, String) async throws -> Void

    @State private var title = ""
    @State private var summary = ""
    @State private var isSaving = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            KodaColors.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 36, height: 4)
                    .padding(.top, 12)
                    .padding(.bottom, 6)

                HStack {
                    Text("Edit meeting")
                        .font(KodaFont.bold(17))
                        .foregroundStyle(KodaColors.onSurface)
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                            .frame(width: 32, height: 32)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(KodaColors.border).frame(height: 1)
                }

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("TITLE")
                                .font(KodaFont.semiBold(10))
                                .kerning(1.4)
                                .foregroundStyle(KodaColors.onSurfaceVariantSoft)

                            TextField("Meeting title", text: $title)
                                .font(KodaFont.regular(15))
                                .foregroundStyle(KodaColors.onSurface)
                                .tint(KodaColors.brandOrange)
                                .padding(14)
                                .background(KodaColors.surfaceHigh)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(KodaColors.border, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .onChange(of: title) { _, v in
                                    if v.count > 120 { title = String(v.prefix(120)) }
                                    errorMessage = nil
                                }

                            Text("\(title.count)/120")
                                .font(KodaFont.regular(11))
                                .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("SUMMARY")
                                .font(KodaFont.semiBold(10))
                                .kerning(1.4)
                                .foregroundStyle(KodaColors.onSurfaceVariantSoft)

                            TextEditor(text: $summary)
                                .font(KodaFont.regular(15))
                                .foregroundStyle(KodaColors.onSurface)
                                .scrollContentBackground(.hidden)
                                .tint(KodaColors.brandOrange)
                                .padding(10)
                                .frame(height: 120)
                                .background(KodaColors.surfaceHigh)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(KodaColors.border, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .onChange(of: summary) { _, v in
                                    if v.count > 500 { summary = String(v.prefix(500)) }
                                }

                            Text("\(summary.count)/500")
                                .font(KodaFont.regular(11))
                                .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }

                        if let errorMessage {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.circle")
                                    .foregroundStyle(KodaColors.errorSoft)
                                Text(errorMessage)
                                    .font(KodaFont.regular(13))
                                    .foregroundStyle(KodaColors.errorSoft)
                                Spacer()
                            }
                            .padding(12)
                            .background(KodaColors.errorSoft.opacity(0.10))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(KodaColors.errorSoft.opacity(0.28), lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        Button {
                            Task { await save() }
                        } label: {
                            Group {
                                if isSaving {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("Save changes")
                                        .font(KodaFont.bold(15))
                                        .foregroundStyle(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(KodaColors.orangeGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(color: KodaColors.brandOrange.opacity(0.36), radius: 14)
                        }
                        .buttonStyle(KodaPressStyle(pressedScale: 0.97))
                        .disabled(isSaving)
                    }
                    .padding(20)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear {
            title = initialTitle
            summary = initialSummary
        }
    }

    private func save() async {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Title cannot be empty."
            return
        }

        isSaving = true
        do {
            try await onSave(trimmed, summary.trimmingCharacters(in: .whitespacesAndNewlines))
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isSaving = false
    }
}

/// Interactive Phase 1 preview sheet opened when tapping the KODA Intelligence banner.
struct ActionItemsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State var items: [ActionItem]

    var body: some View {
        ZStack {
            KodaColors.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 36, height: 4)
                    .padding(.top, 12)
                    .padding(.bottom, 8)

                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(KodaColors.brandOrange)
                        Text("Action Items")
                            .font(KodaFont.bold(18))
                            .foregroundStyle(KodaColors.onSurface)
                    }
                    Spacer()
                    Button("Done") { dismiss() }
                        .font(KodaFont.semiBold(14))
                        .foregroundStyle(KodaColors.primaryPeach)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(KodaColors.border).frame(height: 1)
                }

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach($items) { $item in
                            Button {
                                Haptics.selection()
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                                    item.completed.toggle()
                                }
                            } label: {
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 20))
                                        .foregroundStyle(item.completed ? KodaColors.teal : KodaColors.brandOrange)
                                        .padding(.top, 2)

                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(item.title)
                                            .font(KodaFont.medium(14))
                                            .foregroundStyle(item.completed ? KodaColors.muted : KodaColors.onSurface)
                                            .strikethrough(item.completed)
                                            .multilineTextAlignment(.leading)

                                        HStack(spacing: 8) {
                                            Text(item.owner)
                                            Text("·")
                                            Text(item.dueLabel)
                                            Spacer()
                                            Text(item.destination.displayName)
                                                .font(KodaFont.semiBold(10))
                                                .foregroundStyle(item.destination.accentColor)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 3)
                                                .background(item.destination.accentColor.opacity(0.14))
                                                .clipShape(Capsule())
                                        }
                                        .font(KodaFont.regular(12))
                                        .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                                    }
                                }
                                .padding(14)
                                .background(KodaColors.surfaceContainer)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(KodaColors.border, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
