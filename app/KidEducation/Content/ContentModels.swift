import Foundation

enum Audience: String, Codable, Sendable { case child, parent }

/// 一段文字。v1 只有 zh-Hant。
struct TextItem: Codable, Hashable, Sendable {
    let id: String
    let audience: Audience
    let zhHant: String

    init(id: String, audience: Audience = .child, zhHant: String) {
        self.id = id
        self.audience = audience
        self.zhHant = zhHant
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["id", "audience", "text", "vo", "vo_status"])
        id = try c.required("id")
        audience = try c.required("audience")
        let text: LocalizedText = try c.required("text")
        zhHant = text.zhHant
        if audience == .child {
            let _: String = try c.required("vo")
            let _: String = try c.required("vo_status")
        } else {
            try c.forbid(["vo", "vo_status"])
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: AnyKey.self)
        try c.encode(id, forKey: AnyKey("id"))
        try c.encode(audience, forKey: AnyKey("audience"))
        try c.encode(LocalizedText(zhHant: zhHant), forKey: AnyKey("text"))
        if audience == .child {
            try c.encode("vo/\(id)", forKey: AnyKey("vo"))
            try c.encode("tts_placeholder", forKey: AnyKey("vo_status"))
        }
    }
}

struct LocalizedText: Codable, Hashable, Sendable {
    let zhHant: String

    init(zhHant: String) { self.zhHant = zhHant }

    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["zh-Hant"])
        zhHant = try c.required("zh-Hant")
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: AnyKey.self)
        try c.encode(zhHant, forKey: AnyKey("zh-Hant"))
    }
}

struct Option: Codable, Hashable, Sendable {
    let id: String
    let label: TextItem
    let image: String?
    let sound: String?
    /// 聲音裡說的話：只給旁白念，不顯示、不進無障礙標籤（避免洩漏答案）。
    let soundScript: String?
    let a11yLabel: String?

    init(id: String, label: String, image: String? = nil, sound: String? = nil, soundScript: String? = nil, a11yLabel: String? = nil) {
        self.id = id
        self.label = TextItem(id: "\(id)_label", zhHant: label)
        self.image = image
        self.sound = sound
        self.soundScript = soundScript
        self.a11yLabel = a11yLabel
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["id", "label", "image", "sound", "sound_script", "a11y_label"])
        id = try c.required("id")
        label = try c.required("label")
        image = try c.optional("image")
        sound = try c.optional("sound")
        soundScript = (try c.optional("sound_script") as LocalizedText?)?.zhHant
        a11yLabel = (try c.optional("a11y_label") as LocalizedText?)?.zhHant
        if image != nil, a11yLabel == nil { throw c.fail("有圖必須有 a11y_label") }
        if sound != nil, soundScript == nil || a11yLabel == nil { throw c.fail("有聲音必須有 sound_script 與 a11y_label") }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: AnyKey.self)
        try c.encode(id, forKey: AnyKey("id"))
        try c.encode(label, forKey: AnyKey("label"))
        try c.encodeIfPresent(image, forKey: AnyKey("image"))
        try c.encodeIfPresent(sound, forKey: AnyKey("sound"))
        if let soundScript { try c.encode(LocalizedText(zhHant: soundScript), forKey: AnyKey("sound_script")) }
        if let a11yLabel { try c.encode(LocalizedText(zhHant: a11yLabel), forKey: AnyKey("a11y_label")) }
    }
}

struct Stage: Codable, Hashable, Sendable {
    let image: String
    let a11yLabel: String

    init(image: String, a11yLabel: String) {
        self.image = image
        self.a11yLabel = a11yLabel
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["image", "a11y_label"])
        image = try c.required("image")
        a11yLabel = (try c.required("a11y_label") as LocalizedText).zhHant
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: AnyKey.self)
        try c.encode(image, forKey: AnyKey("image"))
        try c.encode(LocalizedText(zhHant: a11yLabel), forKey: AnyKey("a11y_label"))
    }
}

/// 有答案的關：success／not_yet／reveal 都要有；沒答案的關只有 reveal。
struct Feedback: Hashable, Sendable {
    let success: TextItem?
    let notYet: TextItem?
    let reveal: TextItem?

    init(success: TextItem?, notYet: TextItem?, reveal: TextItem?) {
        self.success = success
        self.notYet = notYet
        self.reveal = reveal
    }

    static func graded(_ success: String, _ notYet: String, _ reveal: String) -> Feedback {
        Feedback(
            success: TextItem(id: "fb_success", zhHant: success),
            notYet: TextItem(id: "fb_not_yet", zhHant: notYet),
            reveal: TextItem(id: "fb_reveal", zhHant: reveal)
        )
    }

    static func graded(_ c: StrictContainer, key: String = "feedback") throws -> Feedback {
        let f = try c.superDecoder(forKey: AnyKey(key)).strict(["success", "not_yet", "reveal"])
        return Feedback(success: try f.required("success"), notYet: try f.required("not_yet"), reveal: try f.required("reveal"))
    }

    static func open(_ c: StrictContainer) throws -> Feedback {
        let f = try c.superDecoder(forKey: AnyKey("feedback")).strict(["reveal"])
        return Feedback(success: nil, notYet: nil, reveal: try f.required("reveal"))
    }
}

enum TransitionHint: String, Codable, Sendable { case none, gentle, celebrate }
