import SwiftUI
import PhotosUI
import UIKit

struct HomeView: View {
    @Environment(SessionStore.self) private var store
    @AppStorage("model") private var model = GeminiService.defaultModel
    @State private var mode = RafiqMode.exam
    @State private var input = ""
    @State private var image: Data?
    @State private var photo: PhotosPickerItem?
    @State private var current: Session?
    @State private var error: String?
    @State private var task: Task<Void, Never>?
    @State private var showCamera = false
    @State private var showSettings = false
    @State private var showHistory = false
    @FocusState private var focused: Bool

    private var canSend: Bool {
        task == nil && (image != nil || !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
            ScrollView {
                VStack(spacing: 16) {
                    if let error {
                        Label(error, systemImage: "exclamationmark.circle").foregroundStyle(.orange).card()
                    }
                    if store.saveFailed {
                        Text("تعذر حفظ السجل على الجهاز.").foregroundStyle(.orange)
                    }
                    if task != nil {
                        ProgressView("يفكر رَفيق…").tint(mode.tint).padding(32)
                        Button("إيقاف", role: .cancel) { task?.cancel() }
                    } else if let current {
                        answerCard(current)
                    } else {
                        welcome(compact: geo.size.height < 480)
                    }
                }
                .padding(16)
                .frame(maxWidth: 680)
                .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: current == nil ? .center : .top)
            }
            .scrollDismissesKeyboard(.interactively)
            }
            .background(Theme.ink.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) { composer }
            .navigationTitle("رَفيق")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("السجل", systemImage: "clock.arrow.circlepath") { showHistory = true }
                        .disabled(task != nil)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("الإعدادات", systemImage: "gearshape") { showSettings = true }
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showHistory) {
                HistoryView { session in
                    current = session
                    mode = session.mode
                    error = nil
                }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { image = $0.compressedJPEG() }.ignoresSafeArea()
            }
            .onChange(of: photo) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self), let picked = UIImage(data: data) {
                        image = picked.compressedJPEG()
                    } else {
                        error = "تعذر فتح الصورة."
                    }
                    photo = nil
                }
            }
        }
        .tint(mode.tint)
    }

    private func welcome(compact: Bool) -> some View {
        VStack(spacing: compact ? 8 : 14) {
            Image(systemName: mode.icon)
                .font(.system(size: compact ? 30 : 52, weight: .light))
                .foregroundStyle(mode.tint)
                .frame(width: compact ? 68 : 120, height: compact ? 68 : 120)
                .background(mode.tint.opacity(0.14), in: Circle())
            Text(mode.title).font(compact ? .title2.bold() : .largeTitle.bold())
            Text(mode.hint)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func answerCard(_ session: Session) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            if !session.question.isEmpty {
                Text(session.question).lineLimit(4).foregroundStyle(.secondary).card()
            }
            VStack(alignment: .leading, spacing: 16) {
                Label(session.mode.title, systemImage: session.mode.icon)
                    .font(.subheadline.bold())
                    .foregroundStyle(session.mode.tint)
                AnswerText(text: session.answer, tint: session.mode.tint)
                Divider()
                Menu {
                    ForEach(RafiqMode.allCases.filter { $0 != session.mode }) { target in
                        Button(target.title, systemImage: target.icon) { convert(session, to: target) }
                    }
                } label: {
                    Label("تحويل النتيجة إلى وضع آخر", systemImage: "arrow.triangle.2.circlepath")
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(session.mode.tint.opacity(0.16), in: RoundedRectangle(cornerRadius: 12))
                }
                HStack {
                    Button("نسخ", systemImage: "doc.on.doc") { UIPasteboard.general.string = session.answer }
                    Spacer()
                    ShareLink(item: session.answer) { Label("مشاركة", systemImage: "square.and.arrow.up") }
                    Spacer()
                    Button("جديد", systemImage: "plus") { current = nil }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(minHeight: 44)
            }
            .card()
        }
    }

    private var composer: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                ForEach(RafiqMode.allCases) { item in
                    Button {
                        mode = item
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: item.icon).font(.body).frame(height: 22)
                            Text(item.title)
                                .font(.caption2.weight(.semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .padding(.horizontal, 2)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .foregroundStyle(mode == item ? Theme.ink : Color.white)
                        .background(mode == item ? item.tint : Theme.surface, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .accessibilityLabel(item.title)
                    .accessibilityAddTraits(mode == item ? .isSelected : [])
                }
            }
            if let image, let preview = UIImage(data: image) {
                HStack {
                    Image(uiImage: preview).resizable().scaledToFit().frame(height: 72).clipShape(RoundedRectangle(cornerRadius: 10))
                    Button("إزالة الصورة", systemImage: "xmark.circle.fill") { self.image = nil }
                    Spacer()
                }
            }
            HStack(alignment: .bottom, spacing: 10) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button { showCamera = true } label: { Image(systemName: "camera").frame(width: 36, height: 44) }
                        .accessibilityLabel("تصوير")
                }
                PhotosPicker(selection: $photo, matching: .images) { Image(systemName: "photo").frame(width: 36, height: 44) }
                    .accessibilityLabel("اختيار من الألبوم")
                TextField(mode.prompt, text: $input, axis: .vertical)
                    .lineLimit(1...5)
                    .focused($focused)
                    .accessibilityIdentifier("input")
                    .padding(12)
                    .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20))
                Button(action: send) {
                    Image(systemName: "arrow.up")
                        .font(.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(width: 44, height: 44)
                        .background(mode.tint, in: Circle())
                }
                .disabled(!canSend)
                .opacity(canSend ? 1 : 0.4)
                .accessibilityLabel("إرسال")
            }
        }
        .padding(12)
        .frame(maxWidth: 680)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func send() {
        let question = input.trimmingCharacters(in: .whitespacesAndNewlines)
        run(mode: mode, question: question, prompt: question.isEmpty ? "تعامل مع الصورة المرفقة حسب الوضع." : question, image: image)
    }

    private func convert(_ session: Session, to target: RafiqMode) {
        mode = target
        let prompt = "أعد معالجة الرد التالي وصياغته وفق وضعك الحالي.\nالسؤال الأصلي: \(session.question)\nالرد:\n\(session.answer)"
        run(mode: target, question: session.question, prompt: prompt, image: nil)
    }

    private func run(mode: RafiqMode, question: String, prompt: String, image attached: Data?) {
        guard task == nil else { return }
        guard let key = KeychainHelper.read() else {
            error = "أضف مفتاح Gemini من الإعدادات أولاً."
            showSettings = true
            return
        }
        error = nil
        focused = false
        let modelName = model
        task = Task {
            defer { task = nil }
            do {
                let answer = try await GeminiService.generate(text: prompt, image: attached, system: mode.systemInstruction, model: modelName, apiKey: key)
                try Task.checkCancellation()
                let session = Session(mode: mode, question: question, answer: answer, hadImage: attached != nil)
                store.add(session)
                current = session
                if attached != nil { image = nil }
                if input.trimmingCharacters(in: .whitespacesAndNewlines) == question { input = "" }
            } catch is CancellationError {
                error = nil
            } catch {
                self.error = error.localizedDescription
            }
        }
    }
}
