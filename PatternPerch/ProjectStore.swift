import Foundation

@MainActor
final class ProjectStore: ObservableObject {
    @Published var projects: [KnitProject] = []
    /// Prototype-only flag so the free-tier gate can be tested.
    /// Real build: replace with StoreKit 2 non-consumable entitlement check.
    @Published var prototypeUnlocked: Bool {
        didSet { UserDefaults.standard.set(prototypeUnlocked, forKey: "prototypeUnlocked") }
    }

    static let freeProjectLimit = 1

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    private var storeURL: URL { documentsURL.appendingPathComponent("projects.json") }
    private var patternsURL: URL { documentsURL.appendingPathComponent("Patterns", isDirectory: true) }

    init() {
        prototypeUnlocked = UserDefaults.standard.bool(forKey: "prototypeUnlocked")
        load()
    }

    var canAddProject: Bool {
        prototypeUnlocked || projects.count < Self.freeProjectLimit
    }

    func pdfURL(for project: KnitProject) -> URL? {
        guard let name = project.pdfFileName else { return nil }
        return patternsURL.appendingPathComponent(name)
    }

    @discardableResult
    func addProject(name: String) -> KnitProject {
        let project = KnitProject(name: name.isEmpty ? "Untitled project" : name)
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

    private func load() {
        guard let data = try? Data(contentsOf: storeURL),
              let decoded = try? JSONDecoder().decode([KnitProject].self, from: data) else { return }
        projects = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(projects) else { return }
        try? data.write(to: storeURL, options: .atomic)
    }
}
