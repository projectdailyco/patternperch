import Foundation

struct KnitProject: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    /// File name (not full path) of the copied PDF inside Documents/Patterns.
    var pdfFileName: String? = nil
    var currentPage: Int = 0
    /// Highlight band position as a fraction (0...1) of the page height, from the top.
    var highlightY: Double = 0.25
    var rowCount: Int = 0
    /// 0 = repeat reminder off; otherwise remind every N rows.
    var repeatEvery: Int = 0
    /// When true, tapping row + / − also nudges the highlight band.
    var highlightLinkedToCounter: Bool = false
    var yarnNotes: String = ""
    var needleNotes: String = ""
    /// Last pattern line sent to the stitch decoder (typed, pasted, or tapped on the PDF).
    var decoderLine: String = ""
    /// "US" or "UK" crochet terminology.
    var terminologyRaw: String = CrochetTerminology.us.rawValue
    /// "日式記号" or "英文縮寫" — both systems supported, per project.
    var patternSystemRaw: String = PatternSystem.japanese.rawValue
    /// Japanese chart rows built cell by cell (symbol ids, bottom row first).
    var chartRows: [[String]] = []
    /// Built-in sample project: does not count against the free-project limit.
    var isSample: Bool = false
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    var terminology: CrochetTerminology {
        get { CrochetTerminology(rawValue: terminologyRaw) ?? .us }
        set { terminologyRaw = newValue.rawValue }
    }

    var patternSystem: PatternSystem {
        get { PatternSystem(rawValue: patternSystemRaw) ?? .japanese }
        set { patternSystemRaw = newValue.rawValue }
    }

    var isRepeatRow: Bool {
        repeatEvery > 0 && rowCount > 0 && rowCount % repeatEvery == 0
    }

    var rowsUntilRepeat: Int? {
        guard repeatEvery > 0 else { return nil }
        let remainder = rowCount % repeatEvery
        return remainder == 0 ? repeatEvery : repeatEvery - remainder
    }

    enum CodingKeys: String, CodingKey {
        case id, name, pdfFileName, currentPage, highlightY, rowCount, repeatEvery
        case highlightLinkedToCounter, yarnNotes, needleNotes, decoderLine
        case patternSystemRaw, chartRows
        case terminologyRaw, isSample, createdAt, updatedAt
    }

    init(id: UUID = UUID(), name: String, pdfFileName: String? = nil, currentPage: Int = 0,
         highlightY: Double = 0.25, rowCount: Int = 0, repeatEvery: Int = 0,
         highlightLinkedToCounter: Bool = false, yarnNotes: String = "", needleNotes: String = "",
         decoderLine: String = "", patternSystemRaw: String = PatternSystem.japanese.rawValue,
         chartRows: [[String]] = [], terminologyRaw: String = CrochetTerminology.us.rawValue,
         isSample: Bool = false, createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.pdfFileName = pdfFileName
        self.currentPage = currentPage
        self.highlightY = highlightY
        self.rowCount = rowCount
        self.repeatEvery = repeatEvery
        self.highlightLinkedToCounter = highlightLinkedToCounter
        self.yarnNotes = yarnNotes
        self.needleNotes = needleNotes
        self.decoderLine = decoderLine
        self.patternSystemRaw = patternSystemRaw
        self.chartRows = chartRows
        self.terminologyRaw = terminologyRaw
        self.isSample = isSample
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Tolerant decoding so projects saved by earlier builds still load
    /// when new fields are added.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Untitled project"
        pdfFileName = try c.decodeIfPresent(String.self, forKey: .pdfFileName)
        currentPage = try c.decodeIfPresent(Int.self, forKey: .currentPage) ?? 0
        highlightY = try c.decodeIfPresent(Double.self, forKey: .highlightY) ?? 0.25
        rowCount = try c.decodeIfPresent(Int.self, forKey: .rowCount) ?? 0
        repeatEvery = try c.decodeIfPresent(Int.self, forKey: .repeatEvery) ?? 0
        highlightLinkedToCounter = try c.decodeIfPresent(Bool.self, forKey: .highlightLinkedToCounter) ?? false
        yarnNotes = try c.decodeIfPresent(String.self, forKey: .yarnNotes) ?? ""
        needleNotes = try c.decodeIfPresent(String.self, forKey: .needleNotes) ?? ""
        decoderLine = try c.decodeIfPresent(String.self, forKey: .decoderLine) ?? ""
        patternSystemRaw = try c.decodeIfPresent(String.self, forKey: .patternSystemRaw) ?? PatternSystem.japanese.rawValue
        chartRows = try c.decodeIfPresent([[String]].self, forKey: .chartRows) ?? []
        terminologyRaw = try c.decodeIfPresent(String.self, forKey: .terminologyRaw) ?? CrochetTerminology.us.rawValue
        isSample = try c.decodeIfPresent(Bool.self, forKey: .isSample) ?? false
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try c.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }
}

/// Portable single-project export file (JSON). The PDF travels inside as
/// base64 so an export is self-contained and restorable on another device.
struct ProjectExport: Codable {
    var version: Int = 1
    var exportedAt: Date = Date()
    var project: KnitProject
    var pdfBase64: String? = nil
}
