import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(AppViewModel.self) private var vm
    @Environment(\.colorScheme) private var scheme
    @Query private var words: [Word]

    @State private var showAddWord   = false
    @State private var showWordList  = false
    @State private var navigateMode: CardMode? = nil

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                AppTheme.background(scheme).ignoresSafeArea()

                VStack(spacing: 32) {
                    Spacer()

                    // Title + word count
                    VStack(spacing: 6) {
                        Text("Карточки")
                            .font(AppTheme.inter(size: 34, weight: .bold))
                            .foregroundStyle(.primary)
                        Text(wordCountLabel)
                            .font(AppTheme.inter(size: 15))
                            .foregroundStyle(AppTheme.variant(scheme))
                    }

                    // Mode buttons
                    VStack(spacing: 16) {
                        ForEach(CardMode.allCases, id: \.rawValue) { mode in
                            ModeButton(mode: mode, disabled: words.isEmpty) {
                                navigateMode = mode
                            }
                        }
                    }
                    .padding(.horizontal, 24)

                    if words.isEmpty {
                        Text("Добавьте слова, чтобы начать")
                            .font(AppTheme.inter(size: 14))
                            .foregroundStyle(AppTheme.variant(scheme))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    Spacer()
                }

                // FAB — add word
                Button {
                    showAddWord = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.appPrimary)
                        .clipShape(Circle())
                        .shadow(radius: 4, y: 2)
                }
                .padding(24)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showWordList = true
                        } label: {
                            Image(systemName: "list.bullet")
                                .foregroundStyle(Color.appPrimary)
                        }
                        ThemeToggle()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(item: $navigateMode) { mode in
                CardView(mode: mode, words: words)
            }
        }
        .preferredColorScheme(vm.isDarkTheme ? .dark : .light)
        .sheet(isPresented: $showAddWord) {
            AddWordView()
        }
        .sheet(isPresented: $showWordList) {
            WordListView()
        }
    }

    private var wordCountLabel: String {
        let n = words.count
        switch n {
        case 0:        return "Нет слов"
        case 1:        return "1 слово"
        case 2...4:    return "\(n) слова"
        default:       return "\(n) слов"
        }
    }
}

// MARK: - Mode Button

private struct ModeButton: View {
    @Environment(\.colorScheme) private var scheme
    let mode: CardMode
    let disabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(mode.emoji)
                    .font(AppTheme.inter(size: 20))
                Spacer()
                Text(mode.title)
                    .font(AppTheme.inter(size: 17, weight: .medium))
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(AppTheme.surface(scheme))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(disabled ? AppTheme.outline(scheme) : Color.appPrimary, lineWidth: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
        }
        .disabled(disabled)
        .opacity(disabled ? 0.45 : 1)
        .foregroundStyle(.primary)
    }
}

// MARK: - Theme Toggle

private struct ThemeToggle: View {
    @Environment(AppViewModel.self) private var vm

    var body: some View {
        @Bindable var vm = vm
        Button {
            vm.isDarkTheme.toggle()
        } label: {
            Image(systemName: vm.isDarkTheme ? "sun.max.fill" : "moon.fill")
                .foregroundStyle(Color.appPrimary)
        }
    }
}
