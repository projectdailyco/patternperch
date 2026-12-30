import UIKit

/// Built-in sample pattern, generated as a real text PDF on first launch so
/// every feature (pinch zoom, tap-a-word decoding, highlight, counter) can be
/// tried immediately without importing a file. Text is drawn as text, not an
/// image, so PDFKit word selection works exactly like a designer's PDF.
enum SamplePattern {
    static let projectName = "範例：羅紋圍巾 Sample Ribbed Scarf"
    static let fileName = "sample-pattern.pdf"
    /// Sample Japanese chart rows (symbol ids) seeded into the sample project.
    static let sampleChartRows: [[String]] = [
        ["kusari","kusari","kusari","naga","naga","naga","kusari","koma","koma","hikinuki"],
        ["koma","koma","koma-inc","koma","koma","koma-dec","koma","koma"],
        ["omote-ami","omote-ami","ura-ami","ura-ami","kakeme","migi-ue","omote-ami","omote-ami"],
    ]
    static let firstLine = "Row 2 (RS): k2, *p2, k2; rep from * 3 times, (k2tog, yo) x4 (22 sts)"

    static func makePDFData() -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        return renderer.pdfData { context in
            drawPage(context: context, pageRect: pageRect, lines: pageOne)
            drawPage(context: context, pageRect: pageRect, lines: pageTwo)
            drawPage(context: context, pageRect: pageRect, lines: pageThree)
        }
    }

    private static func drawPage(context: UIGraphicsPDFRendererContext, pageRect: CGRect, lines: [String]) {
        context.beginPage()
        let margin: CGFloat = 56
        var y: CGFloat = margin
        for (index, line) in lines.enumerated() {
            let isTitle = index == 0
            let isHeading = line.hasPrefix("## ")
            let text = isHeading ? String(line.dropFirst(3)) : line
            let font = isTitle
                ? UIFont.systemFont(ofSize: 26, weight: .bold)
                : isHeading
                    ? UIFont.systemFont(ofSize: 17, weight: .semibold)
                    : UIFont.monospacedSystemFont(ofSize: 15, weight: .regular)
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor.black,
            ]
            let rect = CGRect(x: margin, y: y, width: pageRect.width - margin * 2, height: 60)
            (text as NSString).draw(in: rect, withAttributes: attributes)
            y += isTitle ? 48 : isHeading ? 34 : 30
        }
    }

    private static let pageOne: [String] = [
        "Ribbed Scarf — Sample Pattern",
        "## 點 PDF 上的縮寫，馬上看中文解釋",
        "Tap any abbreviation on this page to decode it.",
        "Pinch to zoom. Drag the yellow band to your row.",
        "",
        "## Abbreviations",
        "k = knit    p = purl    yo = yarn over",
        "k2tog = knit two together    ssk = slip slip knit",
        "rep = repeat    RS = right side    WS = wrong side",
        "",
        "## Pattern",
        "CO 48 sts.",
        firstLine,
        "Row 3 (WS): p2, *k2, p2; rep from * 3 times, p2tog, yo, p2",
        "Row 4: k1, (p2, k2) x4, ssk, yo, k2tog, yo, k1",
        "Row 5: *k2, p2* rep 6 times (48 sts)",
        "Row 6: k2, c4f, p2, c4b, k2, pm, k2, p2, sm, k2",
        "Rep rows 2-6 until scarf measures 150 cm.",
        "BO all sts loosely. Weave in ends.",
    ]

    private static let pageTwo: [String] = [
        "Crochet Border — US / UK Warning",
        "## 鉤針美式英式不同，橘色警告要看",
        "US dc = UK tr (tall stitch).",
        "US sc = UK dc (short stitch).",
        "Check which terminology your pattern uses!",
        "",
        "## Border (US terms)",
        "Rnd 1: ch 3, dc in next 3 sts, *ch 1, sk 1, dc* rep 8 times",
        "Rnd 2: sc in each st around, sl st to join (48 sts)",
        "Rnd 3: (2 dc, ch 2, 2 dc) in next st, sk 2, sc, rep to end",
        "Fasten off.",
        "",
        "## 試試看 Try it",
        "1. Tap dc or sc above — see the US/UK warning.",
        "2. Go back to page 1 and tap k2tog.",
        "3. Press the big + counter; set a repeat reminder.",
        "4. Import your own pattern PDF from the project list.",
    ]

    private static let pageThree: [String] = [
        "Japanese Chart — 編み図記号",
        "## 日式記号和英文縮寫兩種都支援",
        "下方的解碼區切到「日式記号」，",
        "點記号一格一格排，馬上看針數。",
        "",
        "## かぎ針 鉤針",
        "鎖編み oval = ch 鎖針",
        "引き抜き編み dot = sl st 引拔針",
        "細編み x = sc 短針",
        "中長編み T = hdc 中長針",
        "長編み T+1 slash = dc 長針",
        "長々編み T+2 slashes = tr 長長針",
        "根部相連 = 加針，頭部相連 = 減針",
        "",
        "## 棒針",
        "表編み | = k 下針   裏編み - = p 上針",
        "かけ目 circle = yo 掛線",
        "右上2目一度 / = k2tog 右傾減針",
        "左上2目一度 \\ = ssk 左傾減針",
        "",
        "## 範例段（已排好在解碼區）",
        "1段: 鎖鎖鎖 長長長 鎖 細細 引抜",
        "2段: 細細 加針 細細 減針 細細",
        "3段: 表表 裏裏 かけ目 右上 表表",
        "編み図由下往上讀。",
    ]
}
