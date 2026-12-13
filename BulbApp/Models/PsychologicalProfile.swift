import Foundation

struct PsychologicalProfile: Decodable {
    struct Axis: Decodable, Identifiable {
        let axis: String
        let n: Int
        let visible: Bool
        let level: String
        var id: String { axis }

        // Сервер определяет уровень по нормам каждой оси. Сырые score не являются процентами.
        var rank: Int? {
            guard visible else { return nil }
            return ["very_low", "low", "mid", "high", "very_high"].firstIndex(of: level).map { $0 + 1 }
        }
    }

    struct Explanation: Decodable {
        struct Narrative: Decodable {
            struct Paragraph: Decodable { let text: String }
            let paragraphs: [Paragraph]
        }
        let source: String
        let text: Narrative?

        var body: String? {
            let paragraphs = text?.paragraphs.map(\.text).filter { !$0.isEmpty } ?? []
            return paragraphs.isEmpty ? nil : paragraphs.joined(separator: "\n\n")
        }
    }

    let axes: [Axis]
    var explanation: Explanation?
    let refreshStatus: String
    let refreshAt: Date?
    let freeMonthly: TestUsage.Monthly?

    var updating: Bool { refreshStatus == "generating" || refreshStatus == "scheduled" }
}
