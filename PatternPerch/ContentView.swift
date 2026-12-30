import SwiftUI
import PDFKit
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var store: ProjectStore
    @EnvironmentObject private var purchases: PurchaseManager
    @State private var path: [UUID] = []
    @State private var showingNewProject = false
    @State private var showingPaywall = false
    @State private var showingImporter = false
    @State private var exportDocument: JSONExportDocument?
    @State private var exportFileName = "PatternPerch-project.json"
    @State private var showingExporter = false
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if store.projects.isEmpty {
                        ContentUnavailableView(
                            "還沒有專案",
                            systemImage: "doc.richtext",
                            description: Text("新增專案、匯入織圖 PDF，就能點字解碼、計行。全部存在手機裡，不用帳號、沒有廣告。"))
                    }
                    ForEach(store.projects) { project in
                        projectCard(project)
                    }
                    footerNote
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("PatternPerch")
            .navigationDestination(for: UUID.self) { id in
                if let project = store.projects.first(where: { $0.id == id }) {
                    ProjectDetailView(project: project)
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            if store.canAddProject(isPro: purchases.isPro) {
                                showingNewProject = true
                            } else {
                                showingPaywall = true
                            }
                        } label: { Label("新增專案", systemImage: "plus") }
                        Button {
                            if store.canAddProject(isPro: purchases.isPro) {
                                showingImporter = true
                            } else {
                                showingPaywall = true
                            }
                        } label: { Label("匯入專案 JSON", systemImage: "square.and.arrow.down") }
                        if !purchases.isPro {
                            Button { showingPaywall = true } label: {
                                Label("解鎖 Pro（一次買斷）", systemImage: "infinity")
                            }
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill").font(.title3)
                    }
                    .accessibilityLabel("新增或匯入專案")
                }
            }
            .sheet(isPresented: $showingNewProject) {
                NewProjectView { name in
                    let project = store.addProject(name: name)
                    path.append(project.id)
                }
            }
            .sheet(isPresented: $showingPaywall) { PaywallView() }
            .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    let scoped = url.startAccessingSecurityScopedResource()
                    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                    do {
                        let data = try Data(contentsOf: url)
                        let project = try store.importProject(from: data, isPro: purchases.isPro)
                        path.append(project.id)
                    } catch {
                        alertMessage = error.localizedDescription
                    }
                case .failure(let error):
                    alertMessage = error.localizedDescription
                }
            }
            .fileExporter(isPresented: $showingExporter, document: exportDocument,
                          contentType: .json, defaultFilename: exportFileName) { result in
                if case .failure(let error) = result {
                    alertMessage = error.localizedDescription
                }
            }
            .alert("PatternPerch", isPresented: Binding(
                get: { alertMessage != nil }, set: { if !$0 { alertMessage = nil } })) {
                Button("好", role: .cancel) {}
            } message: {
                Text(alertMessage ?? "")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("看不懂的那一行，點一下就懂")
                .font(.title2.bold())
            Text("匯入織圖 PDF，點縮寫看繁中解釋與針數；高亮帶停在你織到的那一行。離線、無帳號、無廣告。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if purchases.isPro {
                Label("Pro 已解鎖：無限專案", systemImage: "checkmark.seal.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.green)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            LinearGradient(colors: [Color.accentColor.opacity(0.22), Color.orange.opacity(0.16)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 18))
    }

    private func projectCard(_ project: KnitProject) -> some View {
        Button {
            path.append(project.id)
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(project.isSample ? Color.orange.opacity(0.2) : Color.accentColor.opacity(0.18))
                        .frame(width: 56, height: 56)
                    Image(systemName: project.isSample ? "sparkles" : "doc.richtext.fill")
                        .font(.title2)
                        .foregroundStyle(project.isSample ? .orange : Color.accentColor)
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(project.name)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        if project.isSample {
                            Text("範例")
                                .font(.caption2.bold())
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Color.orange.opacity(0.2), in: Capsule())
                                .foregroundStyle(.orange)
                        }
                    }
                    Text("第 \(project.rowCount) 行\(project.pdfFileName == nil ? " · 尚未匯入 PDF" : " · PDF 第 \(project.currentPage + 1) 頁")")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if project.isRepeatRow {
                        Label("重複行提醒", systemImage: "bell.badge.fill")
                            .font(.caption.bold())
                            .foregroundStyle(.orange)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(project.name)，第 \(project.rowCount) 行")
        .contextMenu {
            Button {
                export(project)
            } label: { Label("匯出專案 JSON", systemImage: "square.and.arrow.up") }
            Button(role: .destructive) {
                store.delete(project)
            } label: { Label("刪除專案", systemImage: "trash") }
        }
    }

    private var footerNote: some View {
        Text("免費版：範例專案＋1 個自己的專案。Pro 一次買斷解鎖無限專案，沒有訂閱。長按專案卡可匯出或刪除。")
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    private func export(_ project: KnitProject) {
        do {
            let data = try store.exportData(for: project)
            exportDocument = JSONExportDocument(data: data)
            exportFileName = "\(project.name)-PatternPerch.json"
            showingExporter = true
        } catch {
            alertMessage = error.localizedDescription
        }
    }
}

struct JSONExportDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

struct NewProjectView: View {
    var onCreate: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section("專案名稱") {
                    TextField("例：媽媽的圍巾、Amigurumi 小熊", text: $name)
                        .focused($focused)
                        .submitLabel(.done)
                        .onSubmit(create)
                }
                Section {
                    Text("建立後匯入織圖 PDF，就能點字解碼。PDF 只存在這支手機，不會上傳。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("新增專案")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("建立") { create() }
                }
            }
            .onAppear { focused = true }
        }
        .presentationDetents([.medium])
    }

    private func create() {
        onCreate(name)
        dismiss()
    }
}

struct PaywallView: View {
    @EnvironmentObject private var purchases: PurchaseManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: "infinity")
                    .font(.system(size: 48))
                    .foregroundStyle(Color.accentColor)
                    .accessibilityHidden(true)
                Text("PatternPerch Pro")
                    .font(.title.bold())
                Text("一次買斷，解鎖無限專案。沒有訂閱、沒有廣告、不用帳號；已買的功能不會被改成訂閱。")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 10) {
                    Label("無限專案與織圖 PDF", systemImage: "checkmark.circle.fill")
                    Label("點字解碼＋針數核對（免費版也有）", systemImage: "checkmark.circle.fill")
                    Label("專案匯出／匯入備份", systemImage: "checkmark.circle.fill")
                }
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))

                if purchases.isPro {
                    Label("已解鎖，謝謝支持", systemImage: "checkmark.seal.fill")
                        .font(.headline).foregroundStyle(.green)
                } else {
                    Button {
                        Task { await purchases.purchase() }
                    } label: {
                        if purchases.isWorking {
                            ProgressView().frame(maxWidth: .infinity)
                        } else {
                            Text("買斷解鎖 \(purchases.displayPrice)")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(purchases.isWorking || purchases.product == nil)
                    if purchases.product == nil {
                        Text("商品尚未在 App Store 上架，暫時無法購買。免費版功能不受影響。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    Button("回復購買") {
                        Task { await purchases.restore() }
                    }
                    .disabled(purchases.isWorking)
                }
                Button("先不用") { dismiss() }
            }
            .padding(24)
        }
        .alert("PatternPerch", isPresented: Binding(
            get: { purchases.errorMessage != nil },
            set: { if !$0 { purchases.errorMessage = nil } })) {
            Button("好", role: .cancel) {}
        } message: {
            Text(purchases.errorMessage ?? "")
        }
        .onChange(of: purchases.isPro) { _, isPro in
            if isPro { dismiss() }
        }
    }
}

// MARK: - Project detail

struct ProjectDetailView: View {
    @EnvironmentObject private var store: ProjectStore
    @State var project: KnitProject
    @State private var document: PDFDocument?
    @State private var showingImporter = false
    @State private var importFailed = false
    @State private var confirmingReset = false
    @State private var mode: PDFInteractionMode = .decode
    @State private var decoderSheet: DecoderSheetItem?
    @State private var scannedAlert = false
    @State private var exportDocument: JSONExportDocument?
    @State private var showingExporter = false
    @ScaledMetric(relativeTo: .largeTitle) private var counterSize: CGFloat = 72

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                pdfCard
                counterCard
                decoderCard
                notesCard
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button { showingImporter = true } label: {
                        Label(document == nil ? "匯入織圖 PDF" : "更換織圖 PDF",
                              systemImage: "doc.badge.plus")
                    }
                    Button { exportProject() } label: {
                        Label("匯出專案 JSON", systemImage: "square.and.arrow.up")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel("專案選項")
            }
        }
        .onAppear(perform: loadDocument)
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.pdf]) { result in
            switch result {
            case .success(let url):
                if let fileName = store.importPDF(from: url, for: project) {
                    project.pdfFileName = fileName
                    project.currentPage = 0
                    project.highlightY = 0.25
                    project.isSample = false
                    persist()
                    loadDocument()
                } else {
                    importFailed = true
                }
            case .failure:
                importFailed = true
            }
        }
        .fileExporter(isPresented: $showingExporter, document: exportDocument,
                      contentType: .json,
                      defaultFilename: "\(project.name)-PatternPerch.json") { _ in }
        .sheet(item: $decoderSheet) { item in
            DecoderSheetView(item: item)
        }
        .alert("無法匯入這個 PDF", isPresented: $importFailed) {
            Button("好", role: .cancel) {}
        }
        .alert("這頁點不到文字", isPresented: $scannedAlert) {
            Button("好", role: .cancel) {}
        } message: {
            Text("這份 PDF 可能是掃描圖，沒有文字層。把織圖那一行貼到下方解碼區，一樣能點字看解釋。")
        }
    }

    // MARK: PDF

    private var pdfCard: some View {
        VStack(spacing: 10) {
            if let document {
                Picker("PDF 操作模式", selection: $mode) {
                    ForEach(PDFInteractionMode.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("PDF 操作模式：點字解碼或移動高亮")

                PDFPageView(
                    document: document,
                    pageIndex: $project.currentPage,
                    highlightY: $project.highlightY,
                    mode: mode,
                    onHighlightCommitted: persist,
                    onTapWord: handleTapWord,
                    onPageChanged: { _ in persist() }
                )
                .frame(height: 460)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .accessibilityLabel(mode == .decode
                    ? "織圖 PDF，點縮寫解碼，雙指縮放"
                    : "織圖 PDF，拖動黃色高亮帶到目前行")

                HStack {
                    Button {
                        project.currentPage = max(project.currentPage - 1, 0)
                        persist()
                    } label: { Image(systemName: "chevron.left") }
                    .disabled(project.currentPage <= 0)
                    .accessibilityLabel("上一頁")
                    Text("第 \(min(project.currentPage + 1, document.pageCount)) / \(document.pageCount) 頁")
                        .font(.subheadline.monospacedDigit())
                        .frame(maxWidth: .infinity)
                    Button {
                        project.currentPage = min(project.currentPage + 1, document.pageCount - 1)
                        persist()
                    } label: { Image(systemName: "chevron.right") }
                    .disabled(project.currentPage >= document.pageCount - 1)
                    .accessibilityLabel("下一頁")
                }
                Text(mode == .decode
                     ? "點 PDF 上的縮寫看中文解釋；雙指捏合縮放。"
                     : "拖動黃色高亮帶到你織到的那一行。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "doc.badge.plus")
                        .font(.system(size: 44))
                        .foregroundStyle(.secondary)
                    Text("匯入你的織圖 PDF").font(.headline)
                    Text("檔案複製進 App，不會上傳。匯入後點縮寫就能解碼。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("匯入 PDF") { showingImporter = true }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 36)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func handleTapWord(_ result: PDFTapResult?) {
        guard let result else {
            scannedAlert = true
            return
        }
        if let line = result.line, line.count > 2 {
            project.decoderLine = line
            persist()
        }
        let token = StitchDecoder.decodeWord(result.word)
        decoderSheet = DecoderSheetItem(token: token, line: result.line ?? project.decoderLine)
    }

    // MARK: Counter

    private var counterCard: some View {
        VStack(spacing: 12) {
            if project.isRepeatRow {
                Label("重複行：檢查織圖的增減針！", systemImage: "bell.badge.fill")
                    .font(.headline)
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(Color.orange.opacity(0.15), in: Capsule())
            }
            HStack(spacing: 28) {
                Button { changeRow(by: -1) } label: {
                    Image(systemName: "minus.circle.fill").font(.system(size: 60))
                }
                .disabled(project.rowCount <= 0)
                .accessibilityLabel("行數減一")

                VStack(spacing: 0) {
                    Text("\(project.rowCount)")
                        .font(.system(size: counterSize, weight: .bold, design: .rounded).monospacedDigit())
                    Text("目前行數").font(.caption).foregroundStyle(.secondary)
                }
                .frame(minWidth: 120)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("目前第 \(project.rowCount) 行")

                Button { changeRow(by: 1) } label: {
                    Image(systemName: "plus.circle.fill").font(.system(size: 60))
                }
                .accessibilityLabel("行數加一，織完一行")
            }
            Toggle("計行時一起移動高亮帶", isOn: $project.highlightLinkedToCounter)
                .onChange(of: project.highlightLinkedToCounter) { persist() }
            Stepper(value: $project.repeatEvery, in: 0...50) {
                Text(project.repeatEvery == 0
                     ? "重複提醒：關"
                     : "每 \(project.repeatEvery) 行提醒一次")
            }
            .onChange(of: project.repeatEvery) { persist() }
            if let remaining = project.rowsUntilRepeat, !project.isRepeatRow {
                Text("再 \(remaining) 行到下一次重複。")
                    .font(.caption).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button("重設行數", role: .destructive) { confirmingReset = true }
                .font(.subheadline)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .alert("行數重設為 0？", isPresented: $confirmingReset) {
            Button("重設", role: .destructive) {
                project.rowCount = 0
                persist()
            }
            Button("取消", role: .cancel) {}
        }
    }

    // MARK: Decoder + notes

    private var decoderCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("織圖系統", selection: Binding(
                get: { project.patternSystem },
                set: { project.patternSystem = $0; persist() })) {
                ForEach(PatternSystem.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("織圖系統：日式記号或英文縮寫，兩種都支援")

            if project.patternSystem == .japanese {
                JapaneseChartView(
                    rows: Binding(get: { project.chartRows },
                                  set: { project.chartRows = $0 }),
                    onPersist: persist)
            } else {
        StitchDecoderView(
            line: Binding(get: { project.decoderLine },
                          set: { project.decoderLine = $0; persist() }),
            terminology: Binding(get: { project.terminology },
                                 set: { project.terminology = $0; persist() }),
            onSelectToken: { token in
                decoderSheet = DecoderSheetItem(token: token, line: project.decoderLine)
            }
        )
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("筆記", systemImage: "note.text").font(.headline)
            TextField("線材（品牌、色號、批號…）", text: $project.yarnNotes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .onChange(of: project.yarnNotes) { persist() }
            TextField("針號 / 鉤針尺寸、密度…", text: $project.needleNotes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .onChange(of: project.needleNotes) { persist() }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    // MARK: Helpers

    private func changeRow(by delta: Int) {
        project.rowCount = max(project.rowCount + delta, 0)
        if project.highlightLinkedToCounter {
            project.highlightY = min(max(project.highlightY + Double(delta) * 0.02, 0), 1)
        }
        persist()
    }

    private func loadDocument() {
        guard let url = store.pdfURL(for: project) else {
            document = nil
            return
        }
        document = PDFDocument(url: url)
    }

    private func exportProject() {
        if let data = try? store.exportData(for: project) {
            exportDocument = JSONExportDocument(data: data)
            showingExporter = true
        }
    }

    private func persist() {
        store.update(project)
    }
}
