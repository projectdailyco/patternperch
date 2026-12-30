import SwiftUI
import PDFKit
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var store: ProjectStore
    @State private var showingNewProject = false
    @State private var newProjectName = ""
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            List {
                if store.projects.isEmpty {
                    ContentUnavailableView(
                        "No projects yet",
                        systemImage: "doc.richtext",
                        description: Text("Add a project, import your pattern PDF, then track rows with the highlight line. Everything stays on this device — no account, no ads.")
                    )
                }
                ForEach(store.projects) { project in
                    NavigationLink(value: project.id) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(project.name).font(.headline)
                            Text("Row \(project.rowCount)\(project.pdfFileName == nil ? " · no PDF yet" : " · page \(project.currentPage + 1)")")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { offsets in
                    for project in offsets.map({ store.projects[$0] }) {
                        store.delete(project)
                    }
                }
            }
            .navigationTitle("PatternPerch")
            .navigationDestination(for: UUID.self) { id in
                if let project = store.projects.first(where: { $0.id == id }) {
                    ProjectDetailView(project: project)
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        if store.canAddProject {
                            newProjectName = ""
                            showingNewProject = true
                        } else {
                            showingPaywall = true
                        }
                    } label: {
                        Label("New project", systemImage: "plus")
                    }
                }
            }
            .alert("New project", isPresented: $showingNewProject) {
                TextField("Project name", text: $newProjectName)
                Button("Add") { store.addProject(name: newProjectName) }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }
}

/// Placeholder only — no real purchase is wired up in this prototype.
struct PaywallView: View {
    @EnvironmentObject private var store: ProjectStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "infinity")
                .font(.system(size: 44))
            Text("Unlimited projects")
                .font(.title2.bold())
            Text("Free includes 1 project. Unlock unlimited projects, repeat reminders and notes with a one-time purchase — no subscription, no ads, no account.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Text("US$7.99 one-time")
                .font(.headline)
            Button("Unlock (placeholder)") {}
                .buttonStyle(.borderedProminent)
                .disabled(true)
            Button("Prototype only: unlock for testing") {
                store.prototypeUnlocked = true
                dismiss()
            }
            .font(.footnote)
            Button("Not now") { dismiss() }
        }
        .padding(24)
        .presentationDetents([.medium])
    }
}

struct ProjectDetailView: View {
    @EnvironmentObject private var store: ProjectStore
    @State var project: KnitProject
    @State private var document: PDFDocument?
    @State private var showingImporter = false
    @State private var importFailed = false
    @State private var confirmingReset = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                pdfSection
                counterSection
                repeatSection
                Divider()
                StitchDecoderView(projectID: project.id)
                Divider()
                notesSection
            }
            .padding()
        }
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadDocument)
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.pdf]) { result in
            switch result {
            case .success(let url):
                if let fileName = store.importPDF(from: url, for: project) {
                    project.pdfFileName = fileName
                    project.currentPage = 0
                    project.highlightY = 0.25
                    persist()
                    loadDocument()
                } else {
                    importFailed = true
                }
            case .failure:
                importFailed = true
            }
        }
        .alert("Could not import that PDF", isPresented: $importFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    // MARK: - PDF + highlight

    @ViewBuilder
    private var pdfSection: some View {
        if let document {
            VStack(spacing: 8) {
                PDFPageView(
                    document: document,
                    pageIndex: clampedPage(document),
                    highlightY: $project.highlightY,
                    onHighlightCommitted: persist
                )
                .frame(height: 420)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                HStack {
                    Button {
                        project.currentPage = max(project.currentPage - 1, 0)
                        persist()
                    } label: { Image(systemName: "chevron.left") }
                    .disabled(project.currentPage <= 0)

                    Text("Page \(clampedPage(document) + 1) of \(document.pageCount)")
                        .font(.subheadline.monospacedDigit())
                        .frame(maxWidth: .infinity)

                    Button {
                        project.currentPage = min(project.currentPage + 1, document.pageCount - 1)
                        persist()
                    } label: { Image(systemName: "chevron.right") }
                    .disabled(project.currentPage >= document.pageCount - 1)
                }
                Text("Drag on the page to move the highlight line.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Replace PDF") { showingImporter = true }
                    .font(.subheadline)
            }
        } else {
            VStack(spacing: 12) {
                Image(systemName: "doc.badge.plus")
                    .font(.system(size: 40))
                    .foregroundStyle(.secondary)
                Text("Import your pattern PDF")
                    .font(.headline)
                Text("The file is copied into the app and never uploaded.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button("Import PDF") { showingImporter = true }
                    .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Row counter

    private var counterSection: some View {
        VStack(spacing: 8) {
            if project.isRepeatRow {
                Label("Repeat row — check your pattern!", systemImage: "bell.badge.fill")
                    .font(.headline)
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.15), in: Capsule())
            }
            HStack(spacing: 24) {
                Button {
                    changeRow(by: -1)
                } label: {
                    Image(systemName: "minus.circle.fill").font(.system(size: 56))
                }
                .disabled(project.rowCount <= 0)

                VStack(spacing: 0) {
                    Text("\(project.rowCount)")
                        .font(.system(size: 64, weight: .bold, design: .rounded).monospacedDigit())
                    Text("row").font(.caption).foregroundStyle(.secondary)
                }
                .frame(minWidth: 110)

                Button {
                    changeRow(by: 1)
                } label: {
                    Image(systemName: "plus.circle.fill").font(.system(size: 56))
                }
            }
            HStack(spacing: 16) {
                Toggle("Move highlight with counter", isOn: $project.highlightLinkedToCounter)
                    .font(.subheadline)
                    .onChange(of: project.highlightLinkedToCounter) { persist() }
                Button("Reset", role: .destructive) { confirmingReset = true }
                    .font(.subheadline)
            }
        }
        .alert("Reset row counter to 0?", isPresented: $confirmingReset) {
            Button("Reset", role: .destructive) {
                project.rowCount = 0
                persist()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Repeat reminder

    private var repeatSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Stepper(value: $project.repeatEvery, in: 0...50) {
                Text(project.repeatEvery == 0
                     ? "Repeat reminder: off"
                     : "Remind every \(project.repeatEvery) rows")
            }
            .onChange(of: project.repeatEvery) { persist() }
            if let remaining = project.rowsUntilRepeat, !project.isRepeatRow {
                Text("Next repeat in \(remaining) row\(remaining == 1 ? "" : "s").")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Notes

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Notes").font(.headline)
            TextField("Yarn (brand, color, lot…)", text: $project.yarnNotes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .onChange(of: project.yarnNotes) { persist() }
            TextField("Needles / hook size, gauge…", text: $project.needleNotes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .onChange(of: project.needleNotes) { persist() }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Helpers

    private func changeRow(by delta: Int) {
        project.rowCount = max(project.rowCount + delta, 0)
        if project.highlightLinkedToCounter {
            project.highlightY = min(max(project.highlightY + Double(delta) * 0.02, 0), 1)
        }
        persist()
    }

    private func clampedPage(_ document: PDFDocument) -> Int {
        min(max(project.currentPage, 0), max(document.pageCount - 1, 0))
    }

    private func loadDocument() {
        guard let url = store.pdfURL(for: project) else {
            document = nil
            return
        }
        document = PDFDocument(url: url)
    }

    private func persist() {
        store.update(project)
    }
}
