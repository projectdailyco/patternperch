import SwiftUI

// MARK: - Japanese chart symbols (日式編み図記号)
//
// User learned the Japanese method, so both systems live side by side:
// English abbreviations (Decoder.swift) and Japanese chart symbols (here).
// Symbols follow the standard Japanese 編み図記号 (JIS L 0201 based charts
// used in Japanese books). Each symbol carries the Japanese name, reading,
// Traditional Chinese name, English equivalent, stitch counts, and a drawing
// description; the glyph itself is drawn with paths (JapaneseSymbolGlyphView)
// so it looks like the printed chart, not an emoji approximation.
// Note: designers sometimes vary symbols — the pattern's own key wins.

enum PatternSystem: String, CaseIterable, Identifiable {
    case japanese = "日式記号"
    case english = "英文縮寫"
    var id: String { rawValue }
}

enum JapaneseSymbolCategory: String, CaseIterable, Identifiable {
    case crochet = "鉤針 かぎ針"
    case knit = "棒針"
    var id: String { rawValue }
}

/// How to draw the glyph, mirroring the printed chart symbol.
enum JapaneseGlyphKind: Equatable {
    case oval            // 鎖編み horizontal oval
    case filledDot       // 引き抜き編み
    case cross           // 細編み ×
    case post(slashes: Int) // 中長/長/長々編み T with 0/1/2/3 slashes
    case joinedBottom    // 2目編み入れる (increase, legs join at base)
    case joinedTop       // 2目一度 (decrease, heads join at top)
    case shell           // 扇編み fan of posts from one base
    case bobble          // 玉編み clustered posts
    case frontPost       // 表引き post with hook at foot, tip left
    case backPost        // 裏引き post with hook at foot, tip right
    case verticalBar     // 表編み |
    case horizontalBar   // 裏編み −
    case smallCircle     // かけ目 ○
    case diagonalRight   // 右上2目一度 /
    case diagonalLeft    // 左上2目一度 \
    case centerTriple    // 中上3目一度
    case slipBar         // すべり目 tall narrow rectangle
    case twisted         // ねじり表編み vertical with twist foot
    case cableCross      // 交差編み crossing diagonals
    case bindOff         // 伏せ止め step shape
}

struct JapaneseSymbol: Identifiable, Equatable {
    let id: String
    let japanese: String
    let reading: String
    let zhTW: String
    /// English equivalent abbreviation + name, e.g. "dc (US) double crochet".
    let english: String
    let consumes: Int?
    let produces: Int?
    /// What the printed symbol looks like.
    let drawing: String
    /// How to work it / reading note.
    let detail: String
    let category: JapaneseSymbolCategory
    let glyph: JapaneseGlyphKind

    var stitchChangeText: String {
        guard let consumes, let produces else { return "針數：視織圖而定" }
        let delta = produces - consumes
        let sign = delta > 0 ? "+\(delta)" : "\(delta)"
        return "用 \(consumes) 針 → 留 \(produces) 針（\(sign)）"
    }
}

enum JapaneseSymbolDictionary {
    static let symbols: [JapaneseSymbol] = [
        // MARK: 鉤針 かぎ針編み
        .init(id: "kusari", japanese: "鎖編み", reading: "くさりあみ", zhTW: "鎖針",
              english: "ch — chain", consumes: 0, produces: 1,
              drawing: "橫向橢圓 ○，一顆接一顆成鏈",
              detail: "起針、立起針（立ち上がり）、做鏤空空間。立起針是否算 1 針看織圖說明。",
              category: .crochet, glyph: .oval),
        .init(id: "hikinuki", japanese: "引き抜き編み", reading: "ひきぬきあみ", zhTW: "引拔針",
              english: "sl st — slip stitch", consumes: 1, produces: 1,
              drawing: "實心黑點 ●",
              detail: "入針拉線後直接穿過鉤針上的線圈。用來接合圈、移動編織位置，幾乎不增加高度。",
              category: .crochet, glyph: .filledDot),
        .init(id: "koma", japanese: "細編み", reading: "こまあみ", zhTW: "短針",
              english: "sc (US) / dc (UK) — single crochet", consumes: 1, produces: 1,
              drawing: "×（日本常用）或 +",
              detail: "不繞線入針拉線，繞線一次穿過 2 個線圈。高度最低、織面最密。",
              category: .crochet, glyph: .cross),
        .init(id: "chunaga", japanese: "中長編み", reading: "ちゅうながあみ", zhTW: "中長針",
              english: "hdc (US) / htr (UK) — half double crochet", consumes: 1, produces: 1,
              drawing: "T 字，柱上沒有斜線",
              detail: "繞線 1 次入針拉線，繞線一次穿過全部 3 個線圈。高度介於短針與長針之間。",
              category: .crochet, glyph: .post(slashes: 0)),
        .init(id: "naga", japanese: "長編み", reading: "ながあみ", zhTW: "長針",
              english: "dc (US) / tr (UK) — double crochet", consumes: 1, produces: 1,
              drawing: "T 字，柱上有 1 條斜線",
              detail: "繞線 1 次入針拉線，分兩次各穿過 2 個線圈。斜線數 = 入針前繞線次數。",
              category: .crochet, glyph: .post(slashes: 1)),
        .init(id: "naganaga", japanese: "長々編み", reading: "ながながあみ", zhTW: "長長針",
              english: "tr (US) / dtr (UK) — treble crochet", consumes: 1, produces: 1,
              drawing: "T 字，柱上有 2 條斜線",
              detail: "繞線 2 次入針拉線，分三次各穿過 2 個線圈。比長針更高。",
              category: .crochet, glyph: .post(slashes: 2)),
        .init(id: "sanjumaki", japanese: "三つ巻き長編み", reading: "みつまきながあみ", zhTW: "三卷長針",
              english: "dtr (US) — double treble crochet", consumes: 1, produces: 1,
              drawing: "T 字，柱上有 3 條斜線",
              detail: "繞線 3 次入針拉線，分四次各穿過 2 個線圈。",
              category: .crochet, glyph: .post(slashes: 3)),
        .init(id: "koma-inc", japanese: "細編み2目編み入れる", reading: "こまあみにめあみいれる", zhTW: "短針加針（同針 2 短針）",
              english: "2 sc in next st — increase", consumes: 1, produces: 2,
              drawing: "兩個 × 的腳在底部接在一起（根部相連）",
              detail: "同一針裡織 2 個短針，1 針變 2 針。根部相連 = 加針，頭部相連 = 減針，別看反。",
              category: .crochet, glyph: .joinedBottom),
        .init(id: "naga-inc", japanese: "長編み2目編み入れる", reading: "ながあみにめあみいれる", zhTW: "長針加針（同針 2 長針）",
              english: "2 dc in next st — increase", consumes: 1, produces: 2,
              drawing: "兩個長編み記号的腳在底部接在一起",
              detail: "同一針裡織 2 個長針，1 針變 2 針。",
              category: .crochet, glyph: .joinedBottom),
        .init(id: "koma-dec", japanese: "細編み2目一度", reading: "こまあみにめいちど", zhTW: "短針減針（2 併 1）",
              english: "sc2tog — single crochet 2 together", consumes: 2, produces: 1,
              drawing: "兩個 × 的頭在頂部接在一起",
              detail: "兩針各拉線不收完，最後一次繞線穿過全部線圈，2 針變 1 針。",
              category: .crochet, glyph: .joinedTop),
        .init(id: "naga-dec", japanese: "長編み2目一度", reading: "ながあみにめいちど", zhTW: "長針減針（2 併 1）",
              english: "dc2tog — double crochet 2 together", consumes: 2, produces: 1,
              drawing: "兩個長編み記号的頭在頂部接在一起",
              detail: "兩針長針各織到剩 2 個線圈，最後一次繞線全部穿過，2 針變 1 針。",
              category: .crochet, glyph: .joinedTop),
        .init(id: "ougi", japanese: "扇編み", reading: "おうぎあみ", zhTW: "扇形花樣（貝殼針）",
              english: "shell — e.g. 5 dc in next st", consumes: 1, produces: nil,
              drawing: "多根柱子從同一個根部扇形展開",
              detail: "同一針織入多個長針（常見 5 針）成扇形。產出針數看織圖標的根數。",
              category: .crochet, glyph: .shell),
        .init(id: "tama", japanese: "玉編み", reading: "たまあみ", zhTW: "玉編（爆米花／束針）",
              english: "bobble / cluster", consumes: 1, produces: 1,
              drawing: "多根未完成柱子頭尾都收在一起，成橢圓束狀",
              detail: "同針織多個未完成長針，最後一次全部收完，凸起成玉。織圖會標幾針玉編み。",
              category: .crochet, glyph: .bobble),
        .init(id: "omote-hikiage", japanese: "表引き上げ編み", reading: "おもてひきあげあみ", zhTW: "表引長針（前柱針）",
              english: "FPdc — front post double crochet", consumes: 1, produces: 1,
              drawing: "長編み柱的腳部帶鉤形，鉤尖朝左",
              detail: "不入針目，從前段長針的柱子前方繞過去織，凸在正面。與裏引き交替成羅紋風。",
              category: .crochet, glyph: .frontPost),
        .init(id: "ura-hikiage", japanese: "裏引き上げ編み", reading: "うらひきあげあみ", zhTW: "裏引長針（後柱針）",
              english: "BPdc — back post double crochet", consumes: 1, produces: 1,
              drawing: "長編み柱的腳部帶鉤形，鉤尖朝右",
              detail: "從前段長針的柱子後方繞過去織，凹在正面。少數書畫法相反，以織圖凡例為準。",
              category: .crochet, glyph: .backPost),

        // MARK: 棒針編み
        .init(id: "omote-ami", japanese: "表編み", reading: "おもてあみ", zhTW: "下針（正針）",
              english: "k — knit", consumes: 1, produces: 1,
              drawing: "直線 |（有時空白格即表編み，看凡例）",
              detail: "正面看是 V 字。往復織時，編み図以正面為準：裏側行要讀成裏編み。",
              category: .knit, glyph: .verticalBar),
        .init(id: "ura-ami", japanese: "裏編み", reading: "うらあみ", zhTW: "上針（反針）",
              english: "p — purl", consumes: 1, produces: 1,
              drawing: "橫線 −",
              detail: "正面看是橫向凸起。往復織裏側行要讀成表編み。",
              category: .knit, glyph: .horizontalBar),
        .init(id: "kakeme", japanese: "かけ目", reading: "かけめ", zhTW: "掛線（空加針）",
              english: "yo — yarn over", consumes: 0, produces: 1,
              drawing: "小圓圈 ○（棒針圖裡；鉤針圖的橢圓是鎖編み，別混）",
              detail: "線繞過右針一圈，下行織出洞眼並多 1 針，常與減目配對做蕾絲。",
              category: .knit, glyph: .smallCircle),
        .init(id: "migi-ue", japanese: "右上2目一度", reading: "みぎうえにめいちど", zhTW: "右上 2 併 1（右傾減針）",
              english: "k2tog — knit 2 together", consumes: 2, produces: 1,
              drawing: "斜線 /，上端偏右",
              detail: "兩針一起織下針，右邊那針疊在上面，減針線向右斜。",
              category: .knit, glyph: .diagonalRight),
        .init(id: "hidari-ue", japanese: "左上2目一度", reading: "ひだりうえにめいちど", zhTW: "左上 2 併 1（左傾減針）",
              english: "ssk / skp — slip slip knit", consumes: 2, produces: 1,
              drawing: "斜線 \\，上端偏左",
              detail: "滑 1 針、織 1 針、把滑過的針套過去（或 ssk），左邊那針疊在上面，向左斜。",
              category: .knit, glyph: .diagonalLeft),
        .init(id: "naka-ue", japanese: "中上3目一度", reading: "なかうえさんめいちど", zhTW: "中上 3 併 1（置中減針）",
              english: "cdd — centered double decrease", consumes: 3, produces: 1,
              drawing: "三線收束成一點，中間那針在最上面",
              detail: "滑 2 針、織 1 針、兩針一起套過去，3 針變 1 針且不偏斜，蕾絲常用。",
              category: .knit, glyph: .centerTriple),
        .init(id: "suberi", japanese: "すべり目", reading: "すべりめ", zhTW: "滑針（不織移針）",
              english: "sl — slip stitch", consumes: 1, produces: 1,
              drawing: "細長的長方形（比表編み的直線寬）",
              detail: "不織，直接把線圈移到右針。線在前或在後看織圖說明。",
              category: .knit, glyph: .slipBar),
        .init(id: "nejiri", japanese: "ねじり表編み", reading: "ねじりおもてあみ", zhTW: "扭下針",
              english: "ktbl — knit through back loop", consumes: 1, produces: 1,
              drawing: "直線腳部帶扭轉小鉤",
              detail: "穿入線圈後半邊織下針，線圈扭緊，線條更立體，常配羅紋。",
              category: .knit, glyph: .twisted),
        .init(id: "kousa", japanese: "交差編み", reading: "こうさあみ", zhTW: "麻花（交差針）",
              english: "cable — e.g. C4F / C4B", consumes: nil, produces: nil,
              drawing: "兩組斜線交叉，上面那組線條連續",
              detail: "用麻花針把左右針目交換順序。針數不變，幾針交差、向左或右看記號寬度與凡例。",
              category: .knit, glyph: .cableCross),
        .init(id: "fuse-dome", japanese: "伏せ止め", reading: "ふせどめ", zhTW: "收針（伏針）",
              english: "BO — bind off", consumes: 1, produces: 0,
              drawing: "階梯狀折線",
              detail: "織 1 針後把前一針套過去收掉，逐針收邊。鬆緊影響邊緣彈性。",
              category: .knit, glyph: .bindOff),
    ]

    static func symbol(id: String) -> JapaneseSymbol? {
        symbols.first { $0.id == id }
    }
}

/// Decoded result for one chart row built from symbol ids.
struct JapaneseRowDecode: Equatable {
    let symbols: [JapaneseSymbol]
    let totalConsumes: Int
    let totalProduces: Int
    var netChange: Int { totalProduces - totalConsumes }
    let hasVariableCounts: Bool
    /// e.g. "長針、長針、鎖針、短針"
    var zhSequence: String { symbols.map(\.zhTW).joined(separator: "、") }
    /// e.g. "dc (US) / tr (UK) — double crochet; ch — chain"
    var englishSequence: String { symbols.map(\.english).joined(separator: "; ") }
    var japaneseSequence: String { symbols.map(\.japanese).joined(separator: "、") }
}

enum JapaneseChartDecoder {
    static func decode(ids: [String]) -> JapaneseRowDecode {
        let symbols = ids.compactMap { JapaneseSymbolDictionary.symbol(id: $0) }
        return JapaneseRowDecode(
            symbols: symbols,
            totalConsumes: symbols.reduce(0) { $0 + ($1.consumes ?? 0) },
            totalProduces: symbols.reduce(0) { $0 + ($1.produces ?? 0) },
            hasVariableCounts: symbols.contains { $0.consumes == nil || $0.produces == nil }
        )
    }
}

// MARK: - UI

/// Draws a Japanese chart symbol the way it appears in printed 編み図.
struct JapaneseSymbolGlyphView: View {
    let glyph: JapaneseGlyphKind
    var lineWidth: CGFloat = 2

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height
            let cx = w / 2, cy = h / 2
            let stroke = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
            func line(_ a: CGPoint, _ b: CGPoint) {
                var p = Path(); p.move(to: a); p.addLine(to: b)
                context.stroke(p, with: .foreground, style: stroke)
            }
            func post(x: CGFloat, slashes: Int, topY: CGFloat, bottomY: CGFloat) {
                line(CGPoint(x: x - w * 0.16, y: topY), CGPoint(x: x + w * 0.16, y: topY))
                line(CGPoint(x: x, y: topY), CGPoint(x: x, y: bottomY))
                for i in 0..<slashes {
                    let t = CGFloat(i + 1) / CGFloat(slashes + 1)
                    let y = topY + (bottomY - topY) * t
                    line(CGPoint(x: x - w * 0.13, y: y + h * 0.07),
                         CGPoint(x: x + w * 0.13, y: y - h * 0.07))
                }
            }
            switch glyph {
            case .oval:
                context.stroke(Path(ellipseIn: CGRect(x: w * 0.14, y: h * 0.34, width: w * 0.72, height: h * 0.32)),
                               with: .foreground, style: stroke)
            case .filledDot:
                context.fill(Path(ellipseIn: CGRect(x: cx - w * 0.11, y: cy - h * 0.11, width: w * 0.22, height: h * 0.22)),
                             with: .foreground)
            case .cross:
                line(CGPoint(x: w * 0.24, y: h * 0.24), CGPoint(x: w * 0.76, y: h * 0.76))
                line(CGPoint(x: w * 0.76, y: h * 0.24), CGPoint(x: w * 0.24, y: h * 0.76))
            case .post(let slashes):
                post(x: cx, slashes: slashes, topY: h * 0.16, bottomY: h * 0.86)
            case .joinedBottom:
                line(CGPoint(x: w * 0.30, y: h * 0.20), CGPoint(x: cx, y: h * 0.84))
                line(CGPoint(x: w * 0.70, y: h * 0.20), CGPoint(x: cx, y: h * 0.84))
                line(CGPoint(x: w * 0.18, y: h * 0.20), CGPoint(x: w * 0.42, y: h * 0.20))
                line(CGPoint(x: w * 0.58, y: h * 0.20), CGPoint(x: w * 0.82, y: h * 0.20))
            case .joinedTop:
                line(CGPoint(x: cx, y: h * 0.16), CGPoint(x: w * 0.30, y: h * 0.84))
                line(CGPoint(x: cx, y: h * 0.16), CGPoint(x: w * 0.70, y: h * 0.84))
                line(CGPoint(x: w * 0.34, y: h * 0.16), CGPoint(x: w * 0.66, y: h * 0.16))
            case .shell:
                for i in 0..<5 {
                    let x = w * (0.16 + 0.17 * CGFloat(i))
                    line(CGPoint(x: x - w * 0.06, y: h * 0.18), CGPoint(x: x + w * 0.06, y: h * 0.18))
                    line(CGPoint(x: x, y: h * 0.18), CGPoint(x: cx, y: h * 0.86))
                }
            case .bobble:
                for i in 0..<3 {
                    let x = w * (0.32 + 0.18 * CGFloat(i))
                    line(CGPoint(x: x, y: h * 0.20), CGPoint(x: cx, y: h * 0.84))
                    line(CGPoint(x: x, y: h * 0.20), CGPoint(x: cx, y: h * 0.16))
                }
                context.stroke(Path(ellipseIn: CGRect(x: w * 0.24, y: h * 0.14, width: w * 0.52, height: h * 0.74)),
                               with: .foreground, style: stroke)
            case .frontPost, .backPost:
                post(x: cx, slashes: 1, topY: h * 0.14, bottomY: h * 0.70)
                let dir: CGFloat = glyph == .frontPost ? -1 : 1
                var p = Path()
                p.move(to: CGPoint(x: cx, y: h * 0.70))
                p.addQuadCurve(to: CGPoint(x: cx + dir * w * 0.26, y: h * 0.86),
                               control: CGPoint(x: cx + dir * w * 0.05, y: h * 0.88))
                context.stroke(p, with: .foreground, style: stroke)
            case .verticalBar:
                line(CGPoint(x: cx, y: h * 0.14), CGPoint(x: cx, y: h * 0.86))
            case .horizontalBar:
                line(CGPoint(x: w * 0.18, y: cy), CGPoint(x: w * 0.82, y: cy))
            case .smallCircle:
                context.stroke(Path(ellipseIn: CGRect(x: cx - w * 0.20, y: cy - h * 0.20, width: w * 0.40, height: h * 0.40)),
                               with: .foreground, style: stroke)
            case .diagonalRight:
                line(CGPoint(x: w * 0.28, y: h * 0.84), CGPoint(x: w * 0.72, y: h * 0.16))
            case .diagonalLeft:
                line(CGPoint(x: w * 0.28, y: h * 0.16), CGPoint(x: w * 0.72, y: h * 0.84))
            case .centerTriple:
                line(CGPoint(x: cx, y: h * 0.14), CGPoint(x: cx, y: h * 0.86))
                line(CGPoint(x: w * 0.22, y: h * 0.86), CGPoint(x: cx, y: h * 0.30))
                line(CGPoint(x: w * 0.78, y: h * 0.86), CGPoint(x: cx, y: h * 0.30))
            case .slipBar:
                context.stroke(Path(CGRect(x: w * 0.38, y: h * 0.12, width: w * 0.24, height: h * 0.76)),
                               with: .foreground, style: stroke)
            case .twisted:
                line(CGPoint(x: cx, y: h * 0.14), CGPoint(x: cx, y: h * 0.70))
                line(CGPoint(x: w * 0.34, y: h * 0.86), CGPoint(x: w * 0.66, y: h * 0.66))
                line(CGPoint(x: w * 0.66, y: h * 0.86), CGPoint(x: w * 0.34, y: h * 0.66))
            case .cableCross:
                line(CGPoint(x: w * 0.24, y: h * 0.84), CGPoint(x: w * 0.76, y: h * 0.16))
                line(CGPoint(x: w * 0.76, y: h * 0.84), CGPoint(x: cx, y: cy))
                line(CGPoint(x: cx, y: cy), CGPoint(x: w * 0.24, y: h * 0.16))
            case .bindOff:
                var p = Path()
                p.move(to: CGPoint(x: w * 0.16, y: h * 0.78))
                p.addLine(to: CGPoint(x: w * 0.44, y: h * 0.78))
                p.addLine(to: CGPoint(x: w * 0.44, y: h * 0.50))
                p.addLine(to: CGPoint(x: w * 0.72, y: h * 0.50))
                p.addLine(to: CGPoint(x: w * 0.72, y: h * 0.22))
                p.addLine(to: CGPoint(x: w * 0.88, y: h * 0.22))
                context.stroke(p, with: .foreground, style: stroke)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Chart-grid builder: tap palette symbols to build rows cell by cell,
/// tap a cell to see its explanation, decode the whole row with counts.
struct JapaneseChartView: View {
    @Binding var rows: [[String]]
    let onPersist: () -> Void
    @State private var category: JapaneseSymbolCategory = .crochet
    @State private var selected: JapaneseSymbol?
    @State private var currentRow: Int = 0

    private var palette: [JapaneseSymbol] {
        JapaneseSymbolDictionary.symbols.filter { $0.category == category }
    }
    private var safeRow: Int { min(currentRow, max(rows.count - 1, 0)) }
    private var decoded: JapaneseRowDecode {
        JapaneseChartDecoder.decode(ids: rows.indices.contains(safeRow) ? rows[safeRow] : [])
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("日式編み図記号", systemImage: "square.grid.3x3").font(.headline)
            Text("點下方記号，一格一格把織圖那一行排出來；點格子看解釋。編み図由下往上讀，往復織正面行右→左、裏面行左→右。")
                .font(.caption).foregroundStyle(.secondary)

            Picker("記号類別", selection: $category) {
                ForEach(JapaneseSymbolCategory.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            // Palette
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 64), spacing: 8)], spacing: 8) {
                ForEach(palette) { symbol in
                    Button {
                        append(symbol)
                    } label: {
                        VStack(spacing: 2) {
                            JapaneseSymbolGlyphView(glyph: symbol.glyph)
                                .frame(width: 34, height: 34)
                            Text(symbol.japanese).font(.caption2).lineLimit(1)
                            Text(symbol.zhTW).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(Color(.tertiarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("加入\(symbol.japanese)，\(symbol.zhTW)")
                }
            }

            // Rows grid (bottom row first in chart convention: show reversed)
            if rows.isEmpty {
                Text("還沒有行。點上方記号開始排第一行。")
                    .font(.subheadline).foregroundStyle(.secondary)
            } else {
                ForEach(Array(rows.enumerated().reversed()), id: \.offset) { index, row in
                    HStack(alignment: .center, spacing: 8) {
                        Text("\(index + 1)段")
                            .font(.caption.monospacedDigit())
                            .frame(width: 36, alignment: .trailing)
                            .foregroundStyle(index == safeRow ? .primary : .secondary)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 4) {
                                ForEach(Array(row.enumerated()), id: \.offset) { cell, id in
                                    if let symbol = JapaneseSymbolDictionary.symbol(id: id) {
                                        Button {
                                            currentRow = index
                                            selected = symbol
                                        } label: {
                                            JapaneseSymbolGlyphView(glyph: symbol.glyph, lineWidth: 1.6)
                                                .frame(width: 30, height: 30)
                                                .background(index == safeRow
                                                    ? Color.yellow.opacity(0.35)
                                                    : Color(.tertiarySystemGroupedBackground),
                                                    in: RoundedRectangle(cornerRadius: 6))
                                                .overlay(RoundedRectangle(cornerRadius: 6)
                                                    .stroke(Color.secondary.opacity(0.35)))
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel("第\(index + 1)段第\(cell + 1)格，\(symbol.japanese)")
                                    }
                                }
                                if row.isEmpty {
                                    Text("（空行，點記号加入）").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                        Button {
                            currentRow = index
                        } label: {
                            Image(systemName: index == safeRow ? "pencil.circle.fill" : "pencil.circle")
                        }
                        .accessibilityLabel("編輯第\(index + 1)段")
                    }
                }
            }

            HStack(spacing: 10) {
                Button("新增一段") {
                    rows.append([])
                    currentRow = rows.count - 1
                    onPersist()
                }
                Button("複製這段") {
                    guard rows.indices.contains(safeRow) else { return }
                    rows.append(rows[safeRow])
                    currentRow = rows.count - 1
                    onPersist()
                }
                .disabled(rows.isEmpty)
                Button("退一格") {
                    guard rows.indices.contains(safeRow), !rows[safeRow].isEmpty else { return }
                    rows[safeRow].removeLast()
                    onPersist()
                }
                .disabled(rows.isEmpty)
                Button("刪這段", role: .destructive) {
                    guard rows.indices.contains(safeRow) else { return }
                    rows.remove(at: safeRow)
                    currentRow = max(rows.count - 1, 0)
                    onPersist()
                }
                .disabled(rows.isEmpty)
            }
            .font(.subheadline)

            if !decoded.symbols.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("第 \(safeRow + 1) 段解碼").font(.subheadline.bold())
                    Text(decoded.japaneseSequence).font(.subheadline)
                    Text(decoded.zhSequence).font(.subheadline).foregroundStyle(.secondary)
                    Text(decoded.englishSequence).font(.caption).foregroundStyle(.secondary)
                    Text("針數：用掉 \(decoded.totalConsumes) → 留下 \(decoded.totalProduces)（淨 \(decoded.netChange >= 0 ? "+" : "")\(decoded.netChange)）"
                         + (decoded.hasVariableCounts ? "，含扇編み／交差等可變針數，僅供參考" : ""))
                        .font(.subheadline.monospacedDigit())
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.tertiarySystemGroupedBackground),
                            in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .sheet(item: $selected) { symbol in
            JapaneseSymbolDetailView(symbol: symbol)
                .presentationDetents([.medium])
        }
    }

    private func append(_ symbol: JapaneseSymbol) {
        if rows.isEmpty { rows = [[]]; currentRow = 0 }
        rows[safeRow].append(symbol.id)
        onPersist()
    }
}

struct JapaneseSymbolDetailView: View {
    let symbol: JapaneseSymbol
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 16) {
                    JapaneseSymbolGlyphView(glyph: symbol.glyph, lineWidth: 3)
                        .frame(width: 72, height: 72)
                        .background(Color(.secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(symbol.japanese).font(.title2.bold())
                        Text(symbol.reading).font(.subheadline).foregroundStyle(.secondary)
                        Text(symbol.zhTW).font(.headline)
                        Text(symbol.english).font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("關閉") { dismiss() }
                }
                Label(symbol.stitchChangeText, systemImage: "number")
                    .font(.headline.monospacedDigit())
                Text("記号長相：\(symbol.drawing)").font(.body)
                Text(symbol.detail).font(.body)
                Text("設計師偶爾自創記号，以該織圖的凡例（key）為準。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding()
        }
    }
}
