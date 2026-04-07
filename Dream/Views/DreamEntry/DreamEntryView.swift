import SwiftUI

struct DreamEntryView: View {
    @EnvironmentObject var dreamStore: DreamStore
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    @State private var dreamText = ""
    @State private var selectedEmotion: DreamEmotion = .neutral
    @State private var tags: [String] = []
    @State private var newTag = ""
    @State private var isFragment = false
    @State private var dreamTime = Date()
    @State private var showPaywall = false
    @State private var showConfirmation = false
    @FocusState private var isTextFocused: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.bgDefault.ignoresSafeArea()
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: Space.lg) {
                        // Time (auto-detected, editable)
                        timeSelector
                        
                        // Large text input
                        dreamTextInput
                        
                        // Emotion picker
                        emotionPicker
                        
                        // Tags
                        tagSection
                        
                        // Save buttons
                        saveButtons
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, Space.md)
                    .padding(.top, Space.md)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.stardust)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("capture a dream")
                        .font(.system(size: 16, weight: .regular, design: .serif))
                        .foregroundColor(.textPrimary)
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .overlay {
                if showConfirmation {
                    confirmationOverlay
                }
            }
        }
    }
    
    // MARK: - Time Selector
    
    private var timeSelector: some View {
        HStack {
            Image(systemName: "clock")
                .foregroundColor(.stardust)
                .font(.system(size: 14))
            
            DatePicker("", selection: $dreamTime, displayedComponents: [.date, .hourAndMinute])
                .labelsHidden()
                .tint(.gold)
                .colorScheme(.dark)
        }
    }
    
    // MARK: - Dream Text Input
    // "This screen should feel like a blank page in dim light."
    
    private var dreamTextInput: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            ZStack(alignment: .topLeading) {
                if dreamText.isEmpty {
                    Text("what do you remember?")
                        .font(.system(size: 16, weight: .regular, design: .serif))
                        .foregroundColor(.textTertiary)
                        .padding(.top, 14)
                        .padding(.leading, 4)
                }
                
                TextEditor(text: $dreamText)
                    .font(DreamTypography.body1)
                    .foregroundColor(.textPrimary)
                    .focused($isTextFocused)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 180)
            }
            .padding(Space.md)
            .background(Color.bgElevated)
            .cornerRadius(Radius.md)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md)
                    .stroke(isTextFocused ? Color.gold.opacity(0.3) : Color.white.opacity(0.05), lineWidth: 1)
            )
            
            // Voice input and character hint
            HStack {
                Button {
                    // Voice input placeholder
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "mic")
                            .font(.system(size: 14))
                        Text("voice")
                            .font(DreamTypography.subtext)
                    }
                    .foregroundColor(.stardust)
                }
                
                Spacer()
                
                if dreamText.count > 400 {
                    Text("\(dreamText.count)")
                        .font(DreamTypography.subtext)
                        .foregroundColor(.stardust)
                }
            }
        }
    }
    
    // MARK: - Emotion Picker
    // Horizontal scroll of emotions
    
    private var emotionPicker: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Text("how did it feel?")
                .font(.system(size: 14, weight: .regular, design: .serif))
                .foregroundColor(.stardust)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Space.sm) {
                    ForEach(DreamEmotion.allCases) { emotion in
                        Button {
                            withAnimation(.easeOut(duration: 0.15)) {
                                selectedEmotion = emotion
                            }
                        } label: {
                            VStack(spacing: 4) {
                                Text(emotion.emoji)
                                    .font(.system(size: 24))
                                
                                Text(emotion.label)
                                    .font(DreamTypography.subtext)
                                    .foregroundColor(selectedEmotion == emotion ? .gold : .stardust)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(
                                selectedEmotion == emotion
                                ? Color.gold.opacity(0.12)
                                : Color.twilight.opacity(0.4)
                            )
                            .cornerRadius(Radius.sm)
                            .overlay(
                                RoundedRectangle(cornerRadius: Radius.sm)
                                    .stroke(selectedEmotion == emotion ? Color.gold.opacity(0.4) : Color.clear, lineWidth: 1)
                            )
                        }
                        .scaleEffect(selectedEmotion == emotion ? 1.05 : 1.0)
                    }
                }
            }
        }
    }
    
    // MARK: - Tags
    
    private var tagSection: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            Text("themes")
                .font(.system(size: 14, weight: .regular, design: .serif))
                .foregroundColor(.stardust)
            
            // Wrap layout for tags
            FlowLayout(spacing: Space.sm) {
                ForEach(tags, id: \.self) { tag in
                    HStack(spacing: 4) {
                        Text("#\(tag)")
                            .font(DreamTypography.buttonSmall)
                            .foregroundColor(.nebula)
                        
                        Button {
                            tags.removeAll { $0 == tag }
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.nebula.opacity(0.6))
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.nebula.opacity(0.12))
                    .cornerRadius(Radius.sm)
                }
                
                // Add tag button
                HStack(spacing: 4) {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .medium))
                    Text("add tag")
                        .font(DreamTypography.buttonSmall)
                }
                .foregroundColor(.stardust)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.sm)
                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [4]))
                        .foregroundColor(.stardust.opacity(0.3))
                )
                .onTapGesture {
                    // Simple tag input via alert
                    addQuickTag()
                }
            }
            
            // Suggested tags
            if !dreamStore.recentTags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(dreamStore.recentTags.filter { !tags.contains($0) }.prefix(5), id: \.self) { tag in
                            Button {
                                if !tags.contains(tag) { tags.append(tag) }
                            } label: {
                                Text(tag)
                                    .font(DreamTypography.subtext)
                                    .foregroundColor(.stardust)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.twilight.opacity(0.3))
                                    .cornerRadius(4)
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Save Buttons
    
    private var saveButtons: some View {
        VStack(spacing: Space.md) {
            // Primary: Save Dream
            Button {
                saveDream(asFragment: false)
            } label: {
                Text("save dream")
                    .font(DreamTypography.buttonLarge)
                    .foregroundColor(.midnight)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Space.md)
                    .background(Color.gold)
                    .cornerRadius(Radius.lg)
            }
            .disabled(dreamText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(dreamText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.4 : 1.0)
            
            // Secondary: Just a Fragment
            Button {
                saveDream(asFragment: true)
            } label: {
                Text("just a fragment")
                    .font(DreamTypography.buttonLarge)
                    .foregroundColor(.stardust)
            }
            .disabled(dreamText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.top, Space.md)
    }
    
    // MARK: - Actions
    
    private func saveDream(asFragment: Bool) {
        guard !dreamText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        // Free tier limit check
        if !dreamStore.canLogDream(tier: appState.subscriptionTier) {
            showPaywall = true
            return
        }
        
        let dream = DreamEntry(
            content: dreamText,
            emotion: selectedEmotion,
            tags: tags,
            isFragment: asFragment,
            dreamedAt: dreamTime
        )
        
        dreamStore.saveDream(dream)
        
        // Show confirmation
        withAnimation(.easeOut(duration: 0.4)) {
            showConfirmation = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            dismiss()
        }
    }
    
    private func addQuickTag() {
        // In production, this would show a proper tag input sheet
        let commonTags = ["water", "flying", "falling", "recurring", "chase", "family", "house", "animal", "stranger", "school"]
        let unused = commonTags.filter { !tags.contains($0) }
        if let tag = unused.first {
            tags.append(tag)
        }
    }
    
    // MARK: - Confirmation Overlay
    // "that's in your journal now. you can come back to it whenever you want."
    
    private var confirmationOverlay: some View {
        VStack(spacing: Space.md) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 40, weight: .light))
                .foregroundColor(.gold)
            
            Text(isFragment
                 ? "noted. even fragments add up."
                 : "that's in your journal now. you can come back to it whenever you want.")
                .font(.system(size: 14, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Space.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.bgDefault.opacity(0.95))
        .transition(.opacity)
    }
}

// MARK: - Flow Layout (for tags)

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }
    
    private func computeLayout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            positions.append(CGPoint(x: currentX, y: currentY))
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
        }
        
        return (CGSize(width: maxWidth, height: currentY + lineHeight), positions)
    }
}
