import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("model") private var model = GeminiService.defaultModel
    @State private var key = KeychainHelper.read() ?? ""
    @State private var reveal = false
    @State private var testing = false
    @State private var status: String?

    private var cleanKey: String { key.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section("اسم الموديل") {
                    TextField(GeminiService.defaultModel, text: $model)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section {
                    HStack {
                        Group {
                            if reveal {
                                TextField("مفتاح API", text: $key)
                            } else {
                                SecureField("مفتاح API", text: $key)
                            }
                        }
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        Button(reveal ? "إخفاء المفتاح" : "إظهار المفتاح", systemImage: reveal ? "eye.slash" : "eye") { reveal.toggle() }
                            .labelStyle(.iconOnly)
                            .buttonStyle(.borderless)
                    }
                    Button("حفظ المفتاح") {
                        status = KeychainHelper.save(cleanKey) ? "تم حفظ المفتاح." : "تعذر حفظ المفتاح."
                    }
                    .disabled(cleanKey.isEmpty)
                    Button("حذف المفتاح", role: .destructive) {
                        if KeychainHelper.delete() {
                            key = ""
                            status = "تم حذف المفتاح."
                        } else {
                            status = "تعذر حذف المفتاح."
                        }
                    }
                } header: {
                    Text("مفتاح Gemini")
                } footer: {
                    Text("يُحفظ في Keychain على جهازك. تحصل عليه من Google AI Studio.")
                }
                Section {
                    Button(testing ? "جارٍ الاختبار…" : "اختبار الاتصال", action: test)
                        .disabled(testing || cleanKey.isEmpty)
                    if let status { Text(status) }
                }
            }
            .navigationTitle("إعدادات Gemini")
            .toolbar { Button("تم") { dismiss() } }
        }
    }

    private func test() {
        testing = true
        status = nil
        Task {
            do {
                try await GeminiService.testConnection(model: model, apiKey: cleanKey)
                status = "✅ الاتصال ناجح. اضغط «حفظ المفتاح» إن لم تحفظه."
            } catch {
                status = "❌ " + error.localizedDescription
            }
            testing = false
        }
    }
}
