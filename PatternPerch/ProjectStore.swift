import Foundation

@MainActor
final class ProjectStore: ObservableObject {
    @Published var projects: [KnitProject] = []

    static let freeProjectLimit = 1
    private static let seededKey = "sampleProjectSeeded.v1"

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    private var storeURL: URL { documentsURL.appendingPathComponent("projects.json") }
    private var patternsURL: URL { documentsURL.appendingPathComponent("Patterns", isDirectory: true) }

    init() {
        load()
        seedSampleIfNeeded()
    }

    /// Own (non-sample) projects count against the free limit.
    var ownProjectCount: Int { projects.filter { !$0.isSample }.count }

    func canAddProject(isPro: Bool) -> Bool {
        isPro || ownProjectCount < Self.freeProjectLimit
    }

    func pdfURL(for project: KnitProject) -> URL? {
        guard let name = project.pdfFileName else { return nil }
        return patternsURL.appendingPathComponent(name)
    }

    @discardableResult
    func addProject(name: String) -> KnitProject {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let project = KnitProject(name: trimmed.isEmpty ? "Untitled project" : trimmed)
        projects.insert(project, at: 0)
        save()
        return project
    }

    func update(_ project: KnitProject) {
        guard let index = projects.firstIndex(where: { $0.id == project.id }) else { return }
        var copy = project
        copy.updatedAt = Date()
        projects[index] = copy
        save()
    }

    func delete(_ project: KnitProject) {
        if let url = pdfURL(for: project) {
            try? FileManager.default.removeItem(at: url)
        }
        projects.removeAll { $0.id == project.id }
        save()
    }

    /// Copies a user-picked PDF into the app container so it survives relaunch.
    /// Returns the stored file name, or nil on failure.
    func importPDF(from sourceURL: URL, for project: KnitProject) -> String? {
        let scoped = sourceURL.startAccessingSecurityScopedResource()
        defer { if scoped { sourceURL.stopAccessingSecurityScopedResource() } }
        do {
            try FileManager.default.createDirectory(at: patternsURL, withIntermediateDirectories: true)
            let fileName = "\(project.id.uuidString).pdf"
            let destination = patternsURL.appendingPathComponent(fileName)
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: sourceURL, to: destination)
            return fileName
        } catch {
            return nil
        }
    }

    // MARK: - Export / import (JSON, PDF embedded as base64)

    func exportData(for project: KnitProject) throws -> Data {
        var pdfBase64: String?
        if let url = pdfURL(for: project), let data = try? Data(contentsOf: url) {
            pdfBase64 = data.base64EncodedString()
        }
        let payload = ProjectExport(project: project, pdfBase64: pdfBase64)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(payload)
    }

    enum ImportError: LocalizedError {
        case invalidFile
        case needsPro
        var errorDescription: String? {
            switch self {
            case .invalidFile: return "這不是 PatternPerch 匯出的專案檔。"
            case .needsPro: return "免費版只能有 1 個自己的專案。解鎖 Pro 後可匯入更多。"
            }
        }
    }

    @discardableResult
    func importProject(from data: Data, isPro: Bool) throws -> KnitProject {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let payload = try? decoder.decode(ProjectExport.self, from: data) else {
            throw ImportError.invalidFile
        }
        var project = payload.project
        project.isSample = false
        guard canAddProject(isPro: isPro) else { throw ImportError.needsPro }
        // Always mint a fresh identity so importing never clobbers an existing project.
        project.id = UUID()
        project.updatedAt = Date()
        if let base64 = payload.pdfBase64, let pdfData = Data(base64Encoded: base64) {
            try? FileManager.default.createDirectory(at: patternsURL, withIntermediateDirectories: true)
            let fileName = "\(project.id.uuidString).pdf"
            let destination = patternsURL.appendingPathComponent(fileName)
            if (try? pdfData.write(to: destination, options: .atomic)) != nil {
                project.pdfFileName = fileName
            } else {
                project.pdfFileName = nil
            }
        } else {
            project.pdfFileName = nil
        }
        projects.insert(project, at: 0)
        save()
        return project
    }

    // MARK: - Sample seeding

    private func seedSampleIfNeeded() {
        guard !UserDefaults.standard.bool(forKey: Self.seededKey) else { return }
        UserDefaults.standard.set(true, forKey: Self.seededKey)
        guard !projects.contains(where: { $0.isSample }) else { return }
        do {
            try FileManager.default.createDirectory(at: patternsURL, withIntermediateDirectories: true)
            let destination = patternsURL.appendingPathComponent(SamplePattern.fileName)
            try SamplePattern.makePDFData().write(to: destination, options: .atomic)
        } catch {
            return
        }
        var sample = KnitProject(
            name: SamplePattern.projectName,
            pdfFileName: SamplePattern.fileName,
            highlightY: 0.62,
            rowCount: 2,
            repeatEvery: 4,
            yarnNotes: "範例線材：中粗毛線 100g",
            needleNotes: "範例：5.0 mm 棒針 / 鉤針",
            decoderLine: SamplePattern.firstLine,
            chartRows: SamplePattern.sampleChartRows,
            isSample: true
        )
        sample.updatedAt = Date()
        projects.append(sample)
        save()
    }

    // MARK: - Persistence

    private func load() {
        guard let data = try? Data(contentsOf: storeURL) else { return }
        let decoder = JSONDecoder()
        if let decoded = try? decoder.decode([KnitProject].self, from: data) {
            projects = decoded
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(projects) else { return }
        try? data.write(to: storeURL, options: .atomic)
    }
}
