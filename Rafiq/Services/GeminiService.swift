import Foundation

struct GeminiError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

enum GeminiService {
    static let defaultModel = "gemini-3.8-flash"

    private struct Reply: Decodable {
        struct Candidate: Decodable {
            struct Content: Decodable {
                struct Part: Decodable {
                    let text: String?
                    let thought: Bool?
                }
                let parts: [Part]?
            }
            let content: Content?
            let finishReason: String?
        }
        struct Feedback: Decodable { let blockReason: String? }
        let candidates: [Candidate]?
        let promptFeedback: Feedback?
    }

    private struct Failure: Decodable {
        struct Detail: Decodable { let message: String }
        let error: Detail
    }

    static func generate(text: String, image: Data?, system: String, model: String, apiKey: String) async throws -> String {
        let name = model.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-._"))
        guard !name.isEmpty, name.unicodeScalars.allSatisfy(allowed.contains) else {
            throw GeminiError(message: "اسم الموديل غير صالح.")
        }
        var parts: [[String: Any]] = [["text": text]]
        if let image {
            parts.append(["inline_data": ["mime_type": "image/jpeg", "data": image.base64EncodedString()]])
        }
        let body: [String: Any] = [
            "system_instruction": ["parts": [["text": system]]],
            "contents": [["role": "user", "parts": parts]],
            "generationConfig": ["maxOutputTokens": 8192]
        ]
        var components = URLComponents(string: "https://generativelanguage.googleapis.com/v1beta/models/\(name):generateContent")
        components?.queryItems = [URLQueryItem(name: "key", value: apiKey)]
        guard let url = components?.url else { throw GeminiError(message: "تعذر بناء رابط الطلب.") }
        var request = URLRequest(url: url, timeoutInterval: 90)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch let error as URLError {
            switch error.code {
            case .cancelled: throw CancellationError()
            case .timedOut: throw GeminiError(message: "انتهت مهلة الاتصال. حاول مرة أخرى.")
            case .notConnectedToInternet: throw GeminiError(message: "لا يوجد اتصال بالإنترنت.")
            default: throw GeminiError(message: "تعذر الاتصال: \(error.localizedDescription)")
            }
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else {
            let reason = switch status {
            case 400: "طلب غير صالح أو مفتاح خاطئ"
            case 401, 403: "المفتاح مرفوض أو لا يملك صلاحية"
            case 404: "الموديل غير موجود، غيّر اسمه من الإعدادات"
            case 429: "تجاوزت الحد المسموح، انتظر قليلاً"
            case 500...599: "خادم Gemini غير متاح حالياً"
            default: "خطأ غير متوقع"
            }
            let detail = (try? JSONDecoder().decode(Failure.self, from: data))?.error.message ?? ""
            throw GeminiError(message: "\(reason) (\(status))\n\(detail)")
        }
        guard let reply = try? JSONDecoder().decode(Reply.self, from: data) else {
            throw GeminiError(message: "تعذرت قراءة رد الخادم.")
        }
        let candidate = reply.candidates?.first
        let answer = (candidate?.content?.parts ?? []).filter { $0.thought != true }.compactMap(\.text).joined()
        guard !answer.isEmpty else {
            let why = reply.promptFeedback?.blockReason ?? candidate?.finishReason ?? "غير معروف"
            throw GeminiError(message: "لم يرجع الموديل نصاً. السبب: \(why)")
        }
        return candidate?.finishReason == "MAX_TOKENS" ? answer + "\n\n(الرد مقطوع لبلوغ الحد الأقصى)" : answer
    }

    static func testConnection(model: String, apiKey: String) async throws {
        _ = try await generate(text: "قل: تم", image: nil, system: "أجب بكلمة واحدة.", model: model, apiKey: apiKey)
    }
}
