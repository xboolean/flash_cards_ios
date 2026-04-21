import SwiftUI
import SwiftData

struct WordListView: View {
    @Environment(AppViewModel.self) private var vm
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @Query(sort: \Word.createdAt, order: .reverse) private var words: [Word]

    @State private var searchText      = ""
    @State private var showImporter    = false
    @State private var importedCount   = 0
    @State private var showImportToast = false
    @State private var bundleLoaded    = false

    private var filtered: [Word] {
        guard !searchText.isEmpty else { return words }
        let q = searchText.lowercased()
        return words.filter {
            $0.english.lowercased().contains(q) || $0.russian.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background(scheme).ignoresSafeArea()

                Group {
                    if words.isEmpty {
                        emptyState
                    } else {
                        wordList
                    }
                }
            }
            .navigationTitle("Слова")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Поиск")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Готово") { dismiss() }
                        .foregroundStyle(Color.appPrimary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            showImporter = true
                        } label: {
                            Label("Импортировать JSON", systemImage: "square.and.arrow.down")
                        }
                        Button {
                            let n = vm.loadBundle(context: context)
                            importedCount   = n
                            showImportToast = true
                        } label: {
                            Label("Загрузить из приложения", systemImage: "archivebox")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(Color.appPrimary)
                    }
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                if case .success(let urls) = result, let url = urls.first {
                    importedCount   = vm.importJSON(url: url, context: context)
                    showImportToast = true
                }
            }
            .overlay(alignment: .bottom) {
                if showImportToast {
                    toastView
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                withAnimation { showImportToast = false }
                            }
                        }
                }
            }
            .animation(.easeInOut, value: showImportToast)
        }
    }

    // MARK: - Subviews

    private var wordList: some View {
        List {
            ForEach(filtered) { word in
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(word.english)
                            .font(AppTheme.inter(size: 16, weight: .medium))
                            .foregroundStyle(word.isLearned ? AppTheme.variant(scheme) : .primary)
                        Text(word.russian)
                            .font(AppTheme.inter(size: 14))
                            .foregroundStyle(AppTheme.variant(scheme))
                    }
                    Spacer()
                    if word.isLearned {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                            .font(.system(size: 18))
                    }
                }
                .listRowBackground(AppTheme.surface(scheme))
                .swipeActions(edge: .leading) {
                    if word.isLearned {
                        Button {
                            word.isLearned = false
                            try? context.save()
                        } label: {
                            Label("Вернуть", systemImage: "arrow.uturn.left")
                        }
                        .tint(.orange)
                    }
                }
            }
            .onDelete { offsets in
                let toDelete = offsets.map { filtered[$0] }
                vm.deleteWords(toDelete, context: context)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 44))
                .foregroundStyle(AppTheme.variant(scheme))
            Text("Слов пока нет")
                .font(AppTheme.inter(size: 17))
                .foregroundStyle(AppTheme.variant(scheme))
        }
    }

    private var toastView: some View {
        Text(importedCount > 0
             ? "Добавлено слов: \(importedCount)"
             : "Не удалось импортировать")
            .font(AppTheme.inter(size: 14, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(importedCount > 0 ? Color.appPrimary : Color.red)
            .clipShape(Capsule())
            .padding(.bottom, 32)
    }
}
