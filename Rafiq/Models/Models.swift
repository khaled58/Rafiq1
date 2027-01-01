import SwiftUI

enum RafiqMode: String, CaseIterable, Identifiable, Codable {
    case exam, debate, quick, poetry, summary

    var id: String { rawValue }

    private var info: (title: String, icon: String, prompt: String, hint: String) {
        switch self {
        case .exam: ("الاختبارات", "camera.viewfinder", "صوّر السؤال أو اكتبه", "أفرّغ السؤال، وأعرض المعطيات والخطوات ثم النتيجة والفخاخ.")
        case .debate: ("النقاش", "bubble.left.and.bubble.right", "اكتب رأيك وسأختبره", "أطرح اعتراضات واقعية وأكشف نقاط الضعف بلا مجاملة.")
        case .quick: ("سؤال سريع", "bolt", "اسأل أي شيء", "إجابة مركزة ومباشرة.")
        case .poetry: ("القصيد", "quote.opening", "الصق أبياتك هنا", "أراجع القافية وتوازن الصدر والعجز وأقترح بدائل.")
        case .summary: ("التلخيص", "checklist", "الصق النص الطويل هنا", "نقاط قرار، وقائمة تنفيذ، ومسودة جاهزة.")
        }
    }

    var title: String { info.title }
    var icon: String { info.icon }
    var prompt: String { info.prompt }
    var hint: String { info.hint }

    var tint: Color {
        switch self {
        case .exam: Color(red: 0.25, green: 0.71, blue: 0.66)
        case .debate: Color(red: 0.94, green: 0.50, blue: 0.43)
        case .quick: Color(red: 0.91, green: 0.77, blue: 0.49)
        case .poetry: Color(red: 0.75, green: 0.62, blue: 0.93)
        case .summary: Color(red: 0.48, green: 0.69, blue: 0.96)
        }
    }

    var systemInstruction: String {
        let role = switch self {
        case .exam: "وضع الاختبارات: إن وُجدت صورة ففرّغ السؤال أولاً، ثم رتّب: ## السؤال، ## المعطيات، ## الخطوات، ## النتيجة، ## الفخاخ الشائعة. وإن كانت الصورة غير واضحة فاطلب إعادة تصويرها."
        case .debate: "وضع النقاش: اختبر الحجة، وقدّم أقوى الاعتراضات الواقعية، واكشف المغالطات ونقاط الضعف دون مجاملة ودون إهانة، ثم بيّن كيف تُقوّى الحجة."
        case .quick: "وضع الأسئلة السريعة: أجب بإيجاز ومباشرة، وأضف سؤال متابعة قصيراً عند الحاجة فقط."
        case .poetry: "وضع القصيد: راجع القافية والتوازي بين الصدر والعجز، واقترح أبياتاً بديلة أو صياغات شلات وزوامل تحافظ على المعنى واللهجة. اختم دائماً بأن التحقق النهائي من البحر يبقى لأذن الشاعر."
        case .summary: "وضع التلخيص والتفريغ: حوّل المحتوى إلى ## نقاط القرار، ## قائمة التنفيذ، ## مسودة جاهزة. إن كانت صورة ففرّغ نصها أولاً."
        }
        return "أنت رَفيق، مساعد عربي دقيق. أجب بالعربية ما لم يُطلب غيرها، ونسّق بعناوين تبدأ بـ ## ونقاط تبدأ بـ -. لا تختلق معلومات، وصرّح بعدم اليقين.\n" + role
    }
}

struct Session: Identifiable, Codable {
    var id = UUID()
    var date = Date()
    let mode: RafiqMode
    let question: String
    let answer: String
    let hadImage: Bool
}
