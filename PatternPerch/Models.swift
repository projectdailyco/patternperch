import Foundation

struct KnitProject: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    /// File name (not full path) of the copied PDF inside Documents/Patterns.
    var pdfFileName: String? = nil
    var currentPage: Int = 0
    /// Highlight band position as a fraction (0...1) of the page height.
    var highlightY: Double = 0.25
    var rowCount: Int = 0
    /// 0 = repeat reminder off; otherwise remind every N rows.
    var repeatEvery: Int = 0
    /// When true, tapping row + / − also nudges the highlight band.
    var highlightLinkedToCounter: Bool = false
    var yarnNotes: String = ""
    var needleNotes: String = ""
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    var isRepeatRow: Bool {
        repeatEvery > 0 && rowCount > 0 && rowCount % repeatEvery == 0
    }

    var rowsUntilRepeat: Int? {
        guard repeatEvery > 0 else { return nil }
        let remainder = rowCount % repeatEvery
        return remainder == 0 ? repeatEvery : repeatEvery - remainder
    }
}
