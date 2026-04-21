import SwiftUI
import SwiftData

struct AddWordView: View {
    @Environment(AppViewModel.self) private var vm
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var english = ""
    @State private var russian = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background(scheme).ignoresSafeArea()

                VStack(spacing: 20) {
                    inputField(placeholder: "Английский", text: $english)
                    inputField(placeholder: "Русский",    text: $russian)
                    Spacer()
                }
                .padding(24)
            }
            .navigationTitle("Новое слово")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                        .foregroundStyle(Color.appPrimary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        vm.addWord(english: english.trimmingCharacters(in: .whitespaces),
                                   russian: russian.trimmingCharacters(in: .whitespaces),
                                   context: context)
                        dismiss()
                    }
                    .foregroundStyle(Color.appPrimary)
                    .disabled(english.trimmingCharacters(in: .whitespaces).isEmpty ||
                              russian.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func inputField(placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .font(AppTheme.inter(size: 17))
            .padding(16)
            .background(AppTheme.surface(scheme))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(AppTheme.outline(scheme), lineWidth: 1)
            )
    }
}
