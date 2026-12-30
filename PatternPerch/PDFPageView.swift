import SwiftUI
import PDFKit

enum PDFInteractionMode: String, CaseIterable, Identifiable {
    case decode = "點字解碼"
    case highlight = "移動高亮"
    var id: String { rawValue }
}

/// What a tap on the PDF found. `word` is the tapped token; `line` is the
/// whole text line it sits on, when the PDF has an extractable text layer.
struct PDFTapResult {
    let word: String
    let line: String?
}

/// Real PDFView (pinch zoom, scroll, text selection) with:
/// - tap-a-word decoding via `PDFPage.selectionForWord(at:)` +
///   `characterIndex(at:)` line extraction (scanned PDFs return nil and the
///   caller falls back to paste-a-line),
/// - a draggable highlight band whose position is stored as a fraction of
///   page height, so it tracks zoom/scroll/page changes.
struct PDFPageView: UIViewRepresentable {
    let document: PDFDocument
    @Binding var pageIndex: Int
    @Binding var highlightY: Double
    var mode: PDFInteractionMode
    var onHighlightCommitted: () -> Void
    var onTapWord: (PDFTapResult?) -> Void
    var onPageChanged: (Int) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    func makeUIView(context: Context) -> ContainerView {
        let container = ContainerView()
        let pdfView = PDFView()
        pdfView.translatesAutoresizingMaskIntoConstraints = false
        pdfView.displayMode = .singlePage
        pdfView.displayDirection = .vertical
        pdfView.usePageViewController(false)
        pdfView.pageBreakMargins = .zero
        pdfView.backgroundColor = .clear
        pdfView.autoScales = true
        container.addSubview(pdfView)

        let band = UIView()
        band.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.42)
        band.layer.borderColor = UIColor.systemOrange.withAlphaComponent(0.95).cgColor
        band.layer.borderWidth = 1.5
        band.layer.cornerRadius = 5
        band.isUserInteractionEnabled = false
        container.addSubview(band)

        let handle = UILabel()
        handle.text = "↕"
        handle.font = .systemFont(ofSize: 15, weight: .bold)
        handle.textColor = .systemOrange
        handle.textAlignment = .center
        band.addSubview(handle)

        NSLayoutConstraint.activate([
            pdfView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            pdfView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            pdfView.topAnchor.constraint(equalTo: container.topAnchor),
            pdfView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])

        context.coordinator.attach(pdfView: pdfView, band: band, handle: handle, container: container)
        container.onLayout = { [weak coordinator = context.coordinator] in
            coordinator?.layoutBand()
        }
        return container
    }

    func updateUIView(_ container: ContainerView, context: Context) {
        let coordinator = context.coordinator
        coordinator.parent = self
        guard let pdfView = coordinator.pdfView else { return }
        if pdfView.document !== document {
            pdfView.document = document
            coordinator.currentDocument = document
            pdfView.autoScales = true
        }
        let clamped = min(max(pageIndex, 0), max(document.pageCount - 1, 0))
        if let current = pdfView.currentPage,
           document.index(for: current) != clamped,
           let target = document.page(at: clamped) {
            pdfView.go(to: target)
        }
        coordinator.band.isUserInteractionEnabled = (mode == .highlight)
        coordinator.tapRecognizer.isEnabled = (mode == .decode)
        coordinator.layoutBand()
    }

    final class ContainerView: UIView {
        var onLayout: (() -> Void)?
        override func layoutSubviews() {
            super.layoutSubviews()
            onLayout?()
        }
    }

    @MainActor
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var parent: PDFPageView
        private(set) var pdfView: PDFView!
        private(set) var band: UIView!
        private var handle: UILabel!
        private weak var container: ContainerView?
        var currentDocument: PDFDocument?
        private(set) var tapRecognizer: UITapGestureRecognizer!
        private var scrollObservation: NSKeyValueObservation?

        init(parent: PDFPageView) {
            self.parent = parent
        }

        func attach(pdfView: PDFView, band: UIView, handle: UILabel, container: ContainerView) {
            self.pdfView = pdfView
            self.band = band
            self.handle = handle
            self.container = container

            let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
            tap.delegate = self
            pdfView.addGestureRecognizer(tap)
            tapRecognizer = tap

            let pan = UIPanGestureRecognizer(target: self, action: #selector(handleBandPan(_:)))
            band.addGestureRecognizer(pan)

            NotificationCenter.default.addObserver(
                self, selector: #selector(pdfViewChanged),
                name: .PDFViewPageChanged, object: pdfView)
            NotificationCenter.default.addObserver(
                self, selector: #selector(pdfViewChanged),
                name: .PDFViewScaleChanged, object: pdfView)

            // Track internal scrolling so the band stays glued to the page.
            if let scrollView = Self.findScrollView(in: pdfView) {
                scrollObservation = scrollView.observe(\.contentOffset, options: [.new]) { [weak self] _, _ in
                    Task { @MainActor in self?.layoutBand() }
                }
            }
        }

        private static func findScrollView(in view: UIView) -> UIScrollView? {
            if let scroll = view as? UIScrollView { return scroll }
            for subview in view.subviews {
                if let found = findScrollView(in: subview) { return found }
            }
            return nil
        }

        @objc private func pdfViewChanged() {
            if let page = pdfView.currentPage, let document = pdfView.document {
                let index = document.index(for: page)
                if index != parent.pageIndex {
                    parent.pageIndex = index
                    parent.onPageChanged(index)
                }
            }
            layoutBand()
        }

        func layoutBand() {
            guard let pdfView, let band, let container,
                  let page = pdfView.currentPage else {
                band?.isHidden = true
                return
            }
            let bounds = page.bounds(for: .mediaBox)
            guard bounds.height > 0 else { band.isHidden = true; return }
            let fraction = min(max(parent.highlightY, 0), 1)
            let bandPageHeight = bounds.height * 0.045
            let pageRect = CGRect(
                x: bounds.minX,
                y: bounds.maxY - CGFloat(fraction) * bounds.height - bandPageHeight / 2,
                width: bounds.width,
                height: bandPageHeight)
            var viewRect = pdfView.convert(pageRect, from: page)
            // Keep a minimum touch height, centered on the line.
            if viewRect.height < 26 {
                viewRect.origin.y -= (26 - viewRect.height) / 2
                viewRect.size.height = 26
            }
            // Only show the band on the page it belongs to.
            let isCurrentPage = pdfView.document.map { $0.index(for: page) == parent.pageIndex } ?? false
            band.isHidden = !isCurrentPage || !viewRect.intersects(container.bounds)
            band.frame = viewRect
            handle.frame = CGRect(x: viewRect.width - 34, y: 0, width: 30, height: viewRect.height)
            container.bringSubviewToFront(band)
        }

        @objc private func handleBandPan(_ gesture: UIPanGestureRecognizer) {
            guard let page = pdfView.currentPage else { return }
            let point = gesture.location(in: pdfView)
            let pagePoint = pdfView.convert(point, to: page)
            let bounds = page.bounds(for: .mediaBox)
            guard bounds.height > 0 else { return }
            let fraction = 1 - Double((pagePoint.y - bounds.minY) / bounds.height)
            parent.highlightY = min(max(fraction, 0), 1)
            layoutBand()
            if gesture.state == .ended || gesture.state == .cancelled {
                parent.onHighlightCommitted()
            }
        }

        @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
            let point = gesture.location(in: pdfView)
            guard let page = pdfView.page(for: point, nearest: true) else {
                parent.onTapWord(nil)
                return
            }
            let pagePoint = pdfView.convert(point, to: page)

            var word: String?
            if let selection = page.selectionForWord(at: pagePoint),
               let text = selection.string {
                let cleaned = text.trimmingCharacters(
                    in: CharacterSet.alphanumerics.inverted.union(CharacterSet(charactersIn: "-")))
                if !cleaned.isEmpty {
                    word = cleaned
                    pdfView.setCurrentSelection(selection, animate: true)
                }
            }

            // Whole line around the tapped character, for the decoder.
            var line: String?
            let charIndex = page.characterIndex(at: pagePoint)
            if charIndex != NSNotFound, let pageText = page.string {
                let nsText = pageText as NSString
                if charIndex < nsText.length {
                    var start = charIndex
                    while start > 0, nsText.character(at: start - 1) != 10 { start -= 1 }
                    var end = charIndex
                    while end < nsText.length, nsText.character(at: end) != 10 { end += 1 }
                    let rawLine = nsText.substring(with: NSRange(location: start, length: end - start))
                        .trimmingCharacters(in: .whitespaces)
                    if !rawLine.isEmpty { line = rawLine }
                    if word == nil {
                        word = Self.wordAround(index: charIndex, in: nsText)
                    }
                }
            }

            if let word {
                parent.onTapWord(PDFTapResult(word: word, line: line))
            } else {
                parent.onTapWord(nil)
            }
        }

        private static func wordAround(index: Int, in text: NSString) -> String? {
            let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-"))
            var start = index
            while start > 0,
                  let scalar = UnicodeScalar(text.character(at: start - 1)),
                  allowed.contains(scalar) { start -= 1 }
            var end = index
            while end < text.length,
                  let scalar = UnicodeScalar(text.character(at: end)),
                  allowed.contains(scalar) { end += 1 }
            guard end > start else { return nil }
            return text.substring(with: NSRange(location: start, length: end - start))
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            true
        }
    }
}
