import SwiftUI
import PDFKit

/// Renders one PDF page as an image with a draggable highlight band.
/// The band position is a fraction of page height, saved per project,
/// so it stays put across page size / device changes.
struct PDFPageView: View {
    let document: PDFDocument
    let pageIndex: Int
    @Binding var highlightY: Double
    var onHighlightCommitted: () -> Void

    var body: some View {
        GeometryReader { geo in
            if let page = document.page(at: pageIndex) {
                let bounds = page.bounds(for: .mediaBox)
                let aspect = bounds.width / max(bounds.height, 1)
                let fitted = fittedRect(container: geo.size, aspect: aspect)
                ZStack(alignment: .topLeading) {
                    Image(uiImage: page.thumbnail(of: CGSize(width: 1400, height: 1400 / max(aspect, 0.1)), for: .mediaBox))
                        .resizable()
                        .frame(width: fitted.width, height: fitted.height)
                        .offset(x: fitted.minX, y: fitted.minY)
                    highlightBand(in: fitted)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let fraction = (value.location.y - fitted.minY) / max(fitted.height, 1)
                            highlightY = min(max(Double(fraction), 0), 1)
                        }
                        .onEnded { _ in onHighlightCommitted() }
                )
            } else {
                Text("Page unavailable")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private func highlightBand(in rect: CGRect) -> some View {
        let bandHeight = max(rect.height * 0.045, 18)
        let centerY = rect.minY + CGFloat(highlightY) * rect.height
        return RoundedRectangle(cornerRadius: 4)
            .fill(Color.yellow.opacity(0.45))
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.orange.opacity(0.9), lineWidth: 1.5)
            )
            .frame(width: rect.width, height: bandHeight)
            .offset(x: rect.minX, y: centerY - bandHeight / 2)
            .allowsHitTesting(false)
    }

    private func fittedRect(container: CGSize, aspect: CGFloat) -> CGRect {
        let containerAspect = container.width / max(container.height, 1)
        if aspect > containerAspect {
            let height = container.width / aspect
            return CGRect(x: 0, y: (container.height - height) / 2, width: container.width, height: height)
        } else {
            let width = container.height * aspect
            return CGRect(x: (container.width - width) / 2, y: 0, width: width, height: container.height)
        }
    }
}
