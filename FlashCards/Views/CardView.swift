import SwiftUI
import SwiftData

struct CardView: View {
    @Environment(AppViewModel.self) private var vm
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    let mode: CardMode
    let words: [Word]

    @State private var dragOffset: CGFloat = 0
    @State private var cardOpacity: Double = 1
    @State private var cardRotation: Double = 0

    var body: some View {
        ZStack {
            AppTheme.background(scheme).ignoresSafeArea()

            if let word = vm.currentWord {
                VStack(spacing: 32) {
                    Spacer()

                    // Flash card
                    flashCard(word: word)
                        .offset(x: dragOffset)
                        .rotationEffect(.degrees(cardRotation))
                        .opacity(cardOpacity)
                        .gesture(swipeGesture)
                        .onTapGesture {
                            if !vm.isRevealed { vm.revealCard() }
                        }

                    // Hint / Next button
                    if vm.isRevealed {
                        HStack(spacing: 16) {
                            Button("Следующая →") {
                                advanceCard()
                            }
                            .font(AppTheme.inter(size: 17, weight: .semibold))
                            .foregroundStyle(Color.appPrimary)

                            Button("Выучил ✓") {
                                vm.markAsLearned(context: context)
                                resetCardState()
                            }
                            .font(AppTheme.inter(size: 17, weight: .semibold))
                            .foregroundStyle(.green)
                        }
                    } else {
                        Text("Нажмите, чтобы открыть")
                            .font(AppTheme.inter(size: 14))
                            .foregroundStyle(AppTheme.variant(scheme))
                    }

                    Spacer()
                }
                .padding(.horizontal, 24)
            } else {
                Text("Нет слов")
                    .font(AppTheme.inter(size: 20))
                    .foregroundStyle(AppTheme.variant(scheme))
            }
        }
        .navigationTitle(mode.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            vm.startSession(mode: mode, allWords: words)
        }
    }

    // MARK: - Flash Card

    private func flashCard(word: Word) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(AppTheme.surface(scheme))
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)

            VStack(spacing: 24) {
                Text(vm.front(for: word))
                    .font(AppTheme.inter(size: 28, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.primary)

                if vm.isRevealed {
                    Divider()
                        .padding(.horizontal, 32)

                    Text(vm.back(for: word))
                        .font(AppTheme.inter(size: 26))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.appPrimary)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                }
            }
            .padding(36)
            .animation(.easeOut(duration: 0.2), value: vm.isRevealed)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 280)
    }

    // MARK: - Swipe gesture

    private var swipeGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset    = value.translation.width
                cardRotation  = Double(value.translation.width / 20)
                cardOpacity   = max(0.4, 1 - abs(value.translation.width) / 300)
            }
            .onEnded { value in
                if abs(value.translation.width) > 150 {
                    advanceCard(direction: value.translation.width > 0 ? 1 : -1)
                } else {
                    withAnimation(.spring(response: 0.3)) {
                        dragOffset   = 0
                        cardRotation = 0
                        cardOpacity  = 1
                    }
                }
            }
    }

    private func resetCardState() {
        dragOffset   = 0
        cardRotation = 0
        cardOpacity  = 0
        withAnimation(.easeOut(duration: 0.2)) {
            cardOpacity = 1
        }
    }

    private func advanceCard(direction: CGFloat = -1) {
        let exitX = direction * 500.0
        withAnimation(.easeIn(duration: 0.2)) {
            dragOffset   = exitX
            cardRotation = Double(exitX / 20)
            cardOpacity  = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            vm.nextCard()
            dragOffset   = 0
            cardRotation = 0
            cardOpacity  = 0
            withAnimation(.easeOut(duration: 0.2)) {
                cardOpacity = 1
            }
        }
    }
}
