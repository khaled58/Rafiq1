import SwiftUI
import UIKit

enum Theme {
    static let ink = Color(red: 0.055, green: 0.10, blue: 0.14)
    static let surface = Color(red: 0.09, green: 0.15, blue: 0.20)
}

extension View {
    func card() -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20))
    }
}

struct AnswerText: View {
    let text: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(text.components(separatedBy: "\n").enumerated()), id: \.offset) { _, raw in
                line(raw.trimmingCharacters(in: .whitespaces))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .textSelection(.enabled)
    }

    @ViewBuilder
    private func line(_ value: String) -> some View {
        if value.hasPrefix("#") {
            let title = String(value.drop { $0 == "#" || $0 == " " })
            let isTrap = title.contains("الفخاخ")
            Label(title, systemImage: isTrap ? "exclamationmark.triangle.fill" : "diamond.fill")
                .font(.headline)
                .foregroundStyle(isTrap ? Color.orange : tint)
                .padding(.top, 8)
        } else if value.hasPrefix("- ") || value.hasPrefix("* ") {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Circle().fill(tint).frame(width: 6, height: 6)
                Text(styled(String(value.dropFirst(2))))
            }
        } else if !value.isEmpty {
            Text(styled(value)).lineSpacing(5)
        }
    }

    private func styled(_ value: String) -> AttributedString {
        (try? AttributedString(markdown: value)) ?? AttributedString(value)
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    let onImage: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        private let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.onImage(image) }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

extension UIImage {
    func compressedJPEG(maxSide: CGFloat = 1600) -> Data? {
        let scale = min(1, maxSide / max(size.width, size.height))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).jpegData(withCompressionQuality: 0.7) { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
