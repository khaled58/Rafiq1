import SwiftUI

struct HistoryView: View {
    @Environment(SessionStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var confirmClear = false
    let onSelect: (Session) -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.sessions) { session in
                    Button {
                        onSelect(session)
                        dismiss()
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Label(session.mode.title, systemImage: session.mode.icon)
                                .font(.caption.bold())
                                .foregroundStyle(session.mode.tint)
                            Text(session.question.isEmpty ? "سؤال بالصورة" : session.question)
                                .lineLimit(2)
                                .foregroundStyle(.primary)
                            Text(session.date, format: .dateTime)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { store.remove(at: $0) }
            }
            .overlay {
                if store.sessions.isEmpty {
                    ContentUnavailableView("لا توجد جلسات بعد", systemImage: "clock", description: Text("أرسل أول سؤال ليظهر هنا."))
                }
            }
            .navigationTitle("السجل")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("مسح الكل", role: .destructive) { confirmClear = true }
                        .disabled(store.sessions.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) { Button("تم") { dismiss() } }
            }
            .confirmationDialog("مسح كل الجلسات؟", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("مسح الكل", role: .destructive) { store.clear() }
            }
        }
    }
}
