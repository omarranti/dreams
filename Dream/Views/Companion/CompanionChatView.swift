import SwiftUI

struct CompanionChatView: View {
    @EnvironmentObject var companionVM: CompanionViewModel
    @EnvironmentObject var dreamStore: DreamStore
    @EnvironmentObject var appState: AppState
    @State private var inputText = ""
    @State private var showConsent = false
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        ZStack {
            Color.bgDefault.ignoresSafeArea()
            
            if !appState.hasConsentedToCompanion {
                consentOverlay
            } else {
                chatContent
            }
        }
        .sheet(isPresented: $showConsent) {
            ConsentModal(onConsent: {
                appState.hasConsentedToCompanion = true
                showConsent = false
            })
        }
    }
    
    // MARK: - Chat Content
    
    private var chatContent: some View {
        VStack(spacing: 0) {
            // Chat messages
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: Space.md) {
                        // Welcome message if empty
                        if companionVM.messages.isEmpty {
                            welcomeMessage
                        }
                        
                        ForEach(companionVM.messages) { message in
                            ChatBubble(message: message, onConfirm: {
                                companionVM.confirmAction(for: message.id)
                            }, onDecline: {
                                companionVM.declineAction(for: message.id)
                            })
                            .id(message.id)
                        }
                        
                        // Typing indicator
                        if companionVM.isTyping {
                            typingIndicator
                                .id("typing")
                        }
                    }
                    .padding(.horizontal, Space.md)
                    .padding(.vertical, Space.lg)
                }
                .onChange(of: companionVM.messages.count) { _ in
                    if let last = companionVM.messages.last {
                        withAnimation(.easeOut(duration: 0.3)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            // Input bar
            chatInputBar
        }
    }
    
    // MARK: - Welcome Message
    
    private var welcomeMessage: some View {
        VStack(spacing: Space.md) {
            Spacer(minLength: 60)
            
            Image(systemName: "sparkles")
                .font(.system(size: 32))
                .foregroundColor(.gold.opacity(0.6))
            
            Text("this is a space to explore your dreams.")
                .font(.system(size: 16, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
            
            Text("share what you remember, or just start talking.")
                .font(DreamTypography.body2)
                .foregroundColor(.stardust)
                .multilineTextAlignment(.center)
            
            Spacer(minLength: 40)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Typing Indicator
    
    private var typingIndicator: some View {
        HStack(spacing: 4) {
            ForEach(0..<3) { i in
                Circle()
                    .fill(Color.stardust)
                    .frame(width: 6, height: 6)
                    .opacity(0.5)
                    .animation(
                        .easeInOut(duration: 0.6)
                        .repeatForever()
                        .delay(Double(i) * 0.2),
                        value: companionVM.isTyping
                    )
            }
        }
        .padding(.horizontal, Space.md)
        .padding(.vertical, Space.sm)
        .background(Color.bgElevated)
        .cornerRadius(Radius.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Chat Input Bar
    
    private var chatInputBar: some View {
        HStack(spacing: Space.sm) {
            TextField("", text: $inputText, prompt: Text("start typing...").foregroundColor(.textTertiary))
                .font(DreamTypography.body1)
                .foregroundColor(.textPrimary)
                .focused($isInputFocused)
                .padding(.horizontal, Space.md)
                .padding(.vertical, 12)
                .background(Color.bgInput.opacity(0.1))
                .cornerRadius(Radius.xl)
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.xl)
                        .stroke(isInputFocused ? Color.gold.opacity(0.4) : Color.white.opacity(0.05), lineWidth: 1)
                )
            
            // Voice button (placeholder)
            if inputText.isEmpty {
                Button {
                    // Voice input placeholder
                } label: {
                    Image(systemName: "mic")
                        .font(.system(size: 20, weight: .light))
                        .foregroundColor(.stardust)
                        .frame(width: 44, height: 44)
                }
            } else {
                // Send button
                Button {
                    sendMessage()
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.gold)
                }
            }
        }
        .padding(.horizontal, Space.md)
        .padding(.vertical, Space.sm)
        .background(Color.bgElevated)
    }
    
    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        inputText = ""
        companionVM.sendMessage(text, dreamStore: dreamStore)
    }
    
    // MARK: - Consent Overlay
    
    private var consentOverlay: some View {
        VStack(spacing: Space.lg) {
            Spacer()
            
            Image(systemName: "sparkles")
                .font(.system(size: 44))
                .foregroundColor(.gold.opacity(0.5))
            
            Text("before we begin")
                .font(.system(size: 24, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
            
            Text("your companion helps you explore your dreams through conversation. it notices patterns over time and asks questions to help you reflect.")
                .font(DreamTypography.body1)
                .foregroundColor(.stardust)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Space.xl)
            
            VStack(spacing: Space.md) {
                Button {
                    appState.hasConsentedToCompanion = true
                } label: {
                    Text("sounds good")
                        .font(DreamTypography.buttonLarge)
                        .foregroundColor(.midnight)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Space.md)
                        .background(Color.gold)
                        .cornerRadius(Radius.lg)
                }
                
                Button {
                    // Dismiss - user can still log dreams
                } label: {
                    Text("not now")
                        .font(DreamTypography.buttonLarge)
                        .foregroundColor(.stardust)
                }
            }
            .padding(.horizontal, Space.xl)
            
            Text("you can still log dreams without the companion.")
                .font(DreamTypography.body3)
                .foregroundColor(.textTertiary)
            
            Spacer()
        }
    }
}

// MARK: - Consent Modal (Bottom Sheet)

struct ConsentModal: View {
    let onConsent: () -> Void
    
    var body: some View {
        VStack(spacing: Space.lg) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.stardust.opacity(0.3))
                .frame(width: 36, height: 4)
                .padding(.top, Space.md)
            
            Text("a few things to know")
                .font(.system(size: 24, weight: .regular, design: .serif))
                .foregroundColor(.textPrimary)
            
            Text("your companion helps you explore your dreams through conversation. it listens, reflects back what you share, and gently notices patterns over time.")
                .font(DreamTypography.body1)
                .foregroundColor(.stardust)
                .multilineTextAlignment(.center)
            
            Text("your dreams stay private. conversations are processed to help you reflect but are not stored beyond your device unless you enable sync.")
                .font(DreamTypography.body2)
                .foregroundColor(.textTertiary)
                .multilineTextAlignment(.center)
            
            Button {
                onConsent()
            } label: {
                Text("i understand")
                    .font(DreamTypography.buttonLarge)
                    .foregroundColor(.midnight)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Space.md)
                    .background(Color.gold)
                    .cornerRadius(Radius.lg)
            }
            
            Spacer()
        }
        .padding(.horizontal, Space.lg)
        .background(Color.bgElevated)
    }
}

// MARK: - Chat Bubble

struct ChatBubble: View {
    let message: CompanionMessage
    var onConfirm: (() -> Void)? = nil
    var onDecline: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: Space.sm) {
            // Message bubble
            HStack {
                if message.role == .user { Spacer(minLength: 60) }
                
                Text(message.content)
                    .font(DreamTypography.body1)
                    .foregroundColor(message.role == .user ? .textPrimary : .textPrimary)
                    .padding(.horizontal, Space.md)
                    .padding(.vertical, 12)
                    .background(
                        message.role == .user
                        ? Color.gold.opacity(0.15)
                        : Color.bgElevated
                    )
                    .cornerRadius(Radius.lg)
                
                if message.role == .companion { Spacer(minLength: 60) }
            }
            
            // Action card (if present)
            if let action = message.actionCard, action.state == .pending {
                ActionCardView(
                    action: action,
                    onConfirm: { onConfirm?() },
                    onDecline: { onDecline?() }
                )
            }
        }
    }
}

// MARK: - Action Card View

struct ActionCardView: View {
    let action: ActionCard
    let onConfirm: () -> Void
    let onDecline: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            HStack(spacing: Space.sm) {
                Image(systemName: action.type.icon)
                    .foregroundColor(.gold)
                    .font(.system(size: 16))
                
                Text(action.type.title)
                    .font(DreamTypography.buttonSmall)
                    .foregroundColor(.textPrimary)
            }
            
            Text("\"\(action.preview)...\"")
                .font(DreamTypography.body2)
                .foregroundColor(.stardust)
                .lineLimit(2)
            
            HStack(spacing: Space.md) {
                Button(action: onConfirm) {
                    Text("create")
                        .font(DreamTypography.buttonSmall)
                        .foregroundColor(.midnight)
                        .padding(.horizontal, Space.lg)
                        .padding(.vertical, Space.sm)
                        .background(Color.gold)
                        .cornerRadius(Radius.sm)
                }
                
                Button(action: onDecline) {
                    Text("not now")
                        .font(DreamTypography.buttonSmall)
                        .foregroundColor(.stardust)
                }
                
                Spacer()
            }
        }
        .padding(Space.md)
        .background(Color.bgElevated)
        .cornerRadius(Radius.md)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.md)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
