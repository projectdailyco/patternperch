import SwiftUI

// MARK: - Stitch decoder (針法解碼)
//
// Differentiation layer: paste one pattern line, tap each abbreviation chip to
// see what it means in Traditional Chinese + plain English, expand repeats,
// and check how many stitches the line consumes / produces. Fully local:
// the dictionary below is the whole "database" — no network, no AI.

enum CrochetTerminology: String, CaseIterable, Identifiable {
    case us = "US"
    case uk = "UK"
    var id: String { rawValue }
}

struct StitchTerm: Identifiable, Equatable {
    var id: String { abbr }
    /// Canonical abbreviation as printed in patterns, e.g. "k2tog".
    let abbr: String
    /// Other spellings that map to this term, e.g. ["slst", "sl-st"].
    let aliases: [String]
    let english: String
    /// Traditional Chinese plain meaning.
    let zhTW: String
    /// Short how-to / note.
    let detail: String
    /// Stitches used up from the previous row per occurrence (nil = varies).
    let consumes: Int?
    /// Stitches left on the needle/hook per occurrence (nil = varies).
    let produces: Int?
    /// Non-nil for crochet terms whose meaning differs between US and UK patterns.
    let usUkWarning: String?

    init(_ abbr: String, aliases: [String] = [], english: String, zhTW: String,
         detail: String, consumes: Int?, produces: Int?, usUkWarning: String? = nil) {
        self.abbr = abbr
        self.aliases = aliases
        self.english = english
        self.zhTW = zhTW
        self.detail = detail
        self.consumes = consumes
        self.produces = produces
        self.usUkWarning = usUkWarning
    }

    var stitchChangeText: String {
        guard let consumes, let produces else { return "針數：視織圖而定" }
        if consumes == 0 && produces == 0 { return "不改變針數（指示用語）" }
        let delta = produces - consumes
        let sign = delta > 0 ? "+\(delta)" : "\(delta)"
        return "用 \(consumes) 針 → 留 \(produces) 針（\(sign)）"
    }
}

enum StitchDictionary {
    static let terms: [StitchTerm] = [
        // MARK: Knit basics
        .init("k", english: "knit", zhTW: "下針（正針）",
              detail: "右針由左下往右上穿入左針上的線圈，繞線拉出新線圈。k2 = 連織 2 針下針。",
              consumes: 1, produces: 1),
        .init("p", english: "purl", zhTW: "上針（反針）",
              detail: "線在前方，右針由右上往左下穿入，繞線拉出。p2 = 連織 2 針上針。",
              consumes: 1, produces: 1),
        .init("co", aliases: ["cast-on", "caston"], english: "cast on", zhTW: "起針",
              detail: "在針上建立起始線圈。CO 48 = 起 48 針。",
              consumes: 0, produces: 1),
        .init("bo", aliases: ["bind-off", "bindoff", "cast-off", "castoff"], english: "bind off / cast off", zhTW: "收針（伏針）",
              detail: "把線圈一個套過一個收掉，結束邊緣。BO 3 = 收掉 3 針。",
              consumes: 1, produces: 0),
        .init("yo", aliases: ["yon", "yrn"], english: "yarn over", zhTW: "掛線（空加針）",
              detail: "線繞過右針一圈，下行織出一個洞眼並多 1 針，常與減針配對做蕾絲。",
              consumes: 0, produces: 1),
        .init("m1", aliases: ["m1l", "m1r", "make-1"], english: "make one", zhTW: "挑渡線加針",
              detail: "挑起兩針之間的渡線扭織，多出 1 針且幾乎無洞。M1L 向左斜、M1R 向右斜。",
              consumes: 0, produces: 1),
        .init("kfb", english: "knit front and back", zhTW: "同針前後加針",
              detail: "同一針先織下針不落針，再織後半邊下針，1 針變 2 針。",
              consumes: 1, produces: 2),
        .init("pfb", english: "purl front and back", zhTW: "同針前後上針加針",
              detail: "同一針先織上針不落針，再織後半邊上針，1 針變 2 針。",
              consumes: 1, produces: 2),
        .init("inc", english: "increase", zhTW: "加針",
              detail: "泛稱加針，織圖通常會註明方法（M1、kfb、yo 等）。",
              consumes: 1, produces: 2),
        .init("dec", english: "decrease", zhTW: "減針",
              detail: "泛稱減針，織圖通常會註明方法（k2tog、ssk 等）。",
              consumes: 2, produces: 1),
        .init("k2tog", english: "knit two together", zhTW: "右上二併針",
              detail: "兩針一起織下針，向右傾斜的減針。k3tog = 三針併一針。",
              consumes: 2, produces: 1),
        .init("p2tog", english: "purl two together", zhTW: "上針二併針",
              detail: "兩針一起織上針。",
              consumes: 2, produces: 1),
        .init("ssk", english: "slip, slip, knit", zhTW: "左上二併針",
              detail: "滑 1 針、滑 1 針、兩針併織下針，向左傾斜，與 k2tog 對稱。",
              consumes: 2, produces: 1),
        .init("ssp", english: "slip, slip, purl", zhTW: "上針左上二併針",
              detail: "ssk 的上針版，向左傾斜。",
              consumes: 2, produces: 1),
        .init("skp", aliases: ["skpo", "sl1-k1-psso"], english: "slip 1, knit 1, pass slipped stitch over", zhTW: "滑針併針（左傾減針）",
              detail: "滑 1 針、織 1 下針、把滑過的針套過來，效果同 ssk。",
              consumes: 2, produces: 1),
        .init("cdd", aliases: ["s2kp", "sl2-k1-p2sso"], english: "centered double decrease", zhTW: "中央三併針",
              detail: "滑 2 針一起、織 1 下針、套回滑針，3 針變 1 針且不傾斜。",
              consumes: 3, produces: 1),
        .init("sl", english: "slip stitch (knitting)", zhTW: "滑針（不織移針）",
              detail: "把線圈直接移到右針不織。sl1 wyif = 線在前方滑針；wyib = 線在後方。",
              consumes: 1, produces: 1),
        .init("tbl", aliases: ["ktbl", "ptbl"], english: "through the back loop", zhTW: "織後半邊（扭針）",
              detail: "從線圈後半邊入針，針目會扭轉、較緊。ktbl = 扭下針。",
              consumes: 1, produces: 1),
        .init("wyif", english: "with yarn in front", zhTW: "線放在前方",
              detail: "滑針或操作時把線移到織片前方。",
              consumes: 0, produces: 0),
        .init("wyib", english: "with yarn in back", zhTW: "線放在後方",
              detail: "滑針或操作時把線留在織片後方。",
              consumes: 0, produces: 0),
        .init("pm", english: "place marker", zhTW: "放記號圈",
              detail: "在針上放一個記號圈標示位置，不改變針數。",
              consumes: 0, produces: 0),
        .init("sm", aliases: ["slm"], english: "slip marker", zhTW: "滑過記號圈",
              detail: "把記號圈由左針滑到右針，繼續織。",
              consumes: 0, produces: 0),
        .init("rm", english: "remove marker", zhTW: "取下記號圈",
              detail: "移除記號圈，不改變針數。",
              consumes: 0, produces: 0),
        .init("bor", english: "beginning of round", zhTW: "圈的起點",
              detail: "環織時一圈開始的位置，通常放記號圈標示。",
              consumes: 0, produces: 0),
        .init("rs", english: "right side", zhTW: "正面",
              detail: "織片完成後朝外的那一面。Row 1 (RS) = 第 1 行是正面行。",
              consumes: 0, produces: 0),
        .init("ws", english: "wrong side", zhTW: "反面",
              detail: "織片朝內的那一面。",
              consumes: 0, produces: 0),
        .init("st", aliases: ["sts"], english: "stitch(es)", zhTW: "針（針目）",
              detail: "計數單位。48 sts = 共 48 針；in next 3 sts = 在接下來 3 針裡。",
              consumes: 0, produces: 0),
        .init("rep", aliases: ["repeat"], english: "repeat", zhTW: "重複",
              detail: "重複前面標示的段落。*…; rep from * = 從星號處重複。",
              consumes: 0, produces: 0),
        .init("rnd", aliases: ["rnds", "round"], english: "round", zhTW: "圈（環織）",
              detail: "環形編織的一圈，相對於平織的 row（行）。",
              consumes: 0, produces: 0),
        .init("row", english: "row", zhTW: "行（平織）",
              detail: "平織來回的一行。",
              consumes: 0, produces: 0),
        .init("tog", english: "together", zhTW: "一起（併織）",
              detail: "把指定針數併在一起織，如 k2tog、sc2tog。",
              consumes: nil, produces: nil),
        // MARK: Crochet basics (US terms; UK differs — see warnings)
        .init("ch", english: "chain", zhTW: "鎖針（辮子針）",
              detail: "繞線拉過鉤針上的線圈。ch 3 = 鉤 3 個鎖針，常作起立針或洞眼。",
              consumes: 0, produces: 1),
        .init("sl-st", aliases: ["slst", "ss"], english: "slip stitch (crochet)", zhTW: "引拔針",
              detail: "入針、繞線一次拉過所有線圈，常用於接圈或移動位置。",
              consumes: 1, produces: 1),
        .init("sc", english: "single crochet (US)", zhTW: "短針（美式 sc）",
              detail: "入針拉線（鉤上 2 圈），繞線一次拉過 2 圈。",
              consumes: 1, produces: 1,
              usUkWarning: "⚠️ 美英不同：美式 sc（短針）= 英式 dc。英式織圖的 sc 指的是引拔針附近的針法，看到 sc 先確認織圖是美式還是英式。"),
        .init("hdc", english: "half double crochet (US)", zhTW: "中長針（美式 hdc）",
              detail: "先繞線、入針拉線（鉤上 3 圈），繞線一次拉過 3 圈。",
              consumes: 1, produces: 1,
              usUkWarning: "⚠️ 美英不同：美式 hdc（中長針）= 英式 htr。"),
        .init("dc", english: "double crochet (US)", zhTW: "長針（美式 dc）",
              detail: "先繞線、入針拉線（鉤上 3 圈），繞線拉過 2 圈，再繞線拉過 2 圈。",
              consumes: 1, produces: 1,
              usUkWarning: "⚠️ 美英不同：美式 dc（長針）= 英式 tr；英式 dc 其實是美式 sc（短針）。這是最常鉤錯的一組。"),
        .init("tr", aliases: ["treble"], english: "treble crochet (US)", zhTW: "長長針（美式 tr）",
              detail: "繞線兩次、入針拉線（鉤上 4 圈），每次拉過 2 圈共三次。",
              consumes: 1, produces: 1,
              usUkWarning: "⚠️ 美英不同：美式 tr（長長針）= 英式 dtr；英式 tr 其實是美式 dc（長針）。"),
        .init("dtr", english: "double treble crochet (US)", zhTW: "三卷長針（美式 dtr）",
              detail: "繞線三次的更高針法。",
              consumes: 1, produces: 1,
              usUkWarning: "⚠️ 美英不同：美式 dtr = 英式 trtr；英式 dtr 是美式 tr。"),
        .init("sc2tog", english: "single crochet two together", zhTW: "短針二併針（減針）",
              detail: "在兩針各做一半短針後一次收完，2 針變 1 針。",
              consumes: 2, produces: 1),
        .init("dc2tog", english: "double crochet two together", zhTW: "長針二併針（減針）",
              detail: "在兩針各做未完成長針後一次收完，2 針變 1 針。",
              consumes: 2, produces: 1),
        .init("hdc2tog", english: "half double crochet two together", zhTW: "中長針二併針（減針）",
              detail: "中長針版的二併減針。",
              consumes: 2, produces: 1),
        .init("blo", english: "back loop only", zhTW: "只鉤後半邊",
              detail: "只入針目的後半邊，留下前半邊形成稜線（羅紋效果）。",
              consumes: 0, produces: 0),
        .init("flo", english: "front loop only", zhTW: "只鉤前半邊",
              detail: "只入針目的前半邊。",
              consumes: 0, produces: 0),
        .init("sp", aliases: ["sps", "space"], english: "space", zhTW: "洞眼（空位）",
              detail: "前行鎖針形成的空位。in next ch-2 sp = 鉤進下一個 2 鎖針洞眼裡。",
              consumes: 0, produces: 0),
        .init("shell", english: "shell stitch", zhTW: "貝殼針（扇形針）",
              detail: "同一針裡鉤多支長針成扇形，支數以織圖註明為準（如 5-dc shell）。",
              consumes: nil, produces: nil),
        .init("cluster", aliases: ["cl"], english: "cluster stitch", zhTW: "棗形針（未完成針併收）",
              detail: "多支未完成針在頂端一次收完，支數以織圖為準。",
              consumes: nil, produces: nil),
        .init("picot", english: "picot", zhTW: "狗牙針（小耳針）",
              detail: "鉤數個鎖針再引拔回第一針，形成小尖角裝飾。",
              consumes: nil, produces: nil),
        .init("fo", aliases: ["fasten-off"], english: "fasten off", zhTW: "斷線收尾",
              detail: "鉤織結束時拉線穿過最後線圈固定。",
              consumes: 0, produces: 0),
        .init("mr", aliases: ["magic-ring", "magic-circle"], english: "magic ring", zhTW: "魔術圈（環形起針）",
              detail: "繞線成圈在圈內鉤第一圈，可拉緊中心無洞。",
              consumes: 0, produces: 0),
    ]

    /// Longest-first so "k2tog" wins over "k", "sc2tog" over "sc", etc.
    static let lookup: [(key: String, term: StitchTerm)] = {
        var pairs: [(String, StitchTerm)] = []
        for term in terms {
            pairs.append((term.abbr, term))
            for alias in term.aliases { pairs.append((alias, term)) }
        }
        return pairs.sorted { $0.0.count > $1.0.count }
    }()

    static func term(for key: String) -> StitchTerm? {
        lookup.first { $0.key == key }?.term
    }
}

// MARK: - Parsing

struct DecodedToken: Identifiable, Equatable {
    /// Deterministic (index + raw) so selection survives view recomputation.
    var id: String = ""
    /// As it appeared (after repeat expansion), e.g. "k2", "sc", "xyz".
    let raw: String
    let term: StitchTerm?
    /// How many times this stitch is worked, e.g. k2 -> 2, "sc in next 3 sts" -> 3.
    let count: Int
    /// Structural words (in/next/each/turn…) — known, but not a stitch.
    let isStructural: Bool

    var isUnknown: Bool { term == nil && !isStructural }
    var consumes: Int? { term?.consumes.map { $0 * count } }
    var produces: Int? { term?.produces.map { $0 * count } }
}

struct DecodedLine {
    let tokens: [DecodedToken]
    /// Notes about repeat expansion, e.g. "(k2, p2) ×4 已展開".
    let expansionNotes: [String]
    /// Trailing "(48 sts)" style expected total, if the line states one.
    let expectedTotal: Int?

    var knownTokens: [DecodedToken] { tokens.filter { $0.term != nil } }
    var unknownTokens: [DecodedToken] { tokens.filter { $0.isUnknown } }
    var hasUnknownCounts: Bool {
        !unknownTokens.isEmpty || knownTokens.contains { $0.consumes == nil }
    }
    var totalConsumes: Int { knownTokens.compactMap { $0.consumes }.reduce(0, +) }
    var totalProduces: Int { knownTokens.compactMap { $0.produces }.reduce(0, +) }
    var netChange: Int { totalProduces - totalConsumes }
}

enum StitchDecoder {
    private static let structuralWords: Set<String> = [
        "in", "next", "each", "across", "to", "end", "turn", "join", "with",
        "and", "the", "last", "first", "from", "times", "time", "around",
        "over", "under", "of", "at", "same", "prev", "previous", "cont",
        "continue", "beg", "begin", "foll", "following", "rem", "remain",
        "remaining", "alt", "every", "then", "work", "worked", "into",
        "between", "before", "after", "until", "while", "as", "est",
        "established", "patt", "pattern", "set", "up", "even", "straight",
    ]

    static func decode(_ line: String) -> DecodedLine {
        var working = line.trimmingCharacters(in: .whitespacesAndNewlines)
        var notes: [String] = []

        // Trailing expected total, e.g. "… (48 sts)" or "[48 sts]".
        var expectedTotal: Int?
        if let match = firstMatch(in: working, pattern: #"[\(\[]\s*(\d+)\s*(?:sts?|stitches)\s*[\)\]]\s*\.?$"#) {
            expectedTotal = Int(match.groups[0])
            working = match.remainder
        }

        // Strip a leading "Row 12:" / "Rnd 3." label (RS/WS is kept as a token).
        working = replacing(working, pattern: #"^(?:row|rnd|round)\s*\d+\s*[:\.]?\s*"#, with: "")

        let expanded = expandRepeats(working, notes: &notes)
        let tokens = tokenize(expanded)
        return DecodedLine(tokens: tokens, expansionNotes: notes, expectedTotal: expectedTotal)
    }

    /// Decode a single tapped word (from the PDF) into one token.
    static func decodeWord(_ word: String) -> DecodedToken {
        let cleaned = word.trimmingCharacters(in: .whitespacesAndNewlines)
        if let token = decode(cleaned).tokens.first(where: { !$0.isStructural }) {
            return token
        }
        return DecodedToken(id: "tap-\(cleaned)", raw: cleaned, term: nil, count: 1, isStructural: false)
    }

    // MARK: Repeat expansion: (k2, p2) x4 · [k1, yo] 3 times · *p2, k2; rep from * 3 times

    private static func expandRepeats(_ input: String, notes: inout [String]) -> String {
        var text = input
        // Bounded loop: nested repeats expand inside-out over a few passes.
        for _ in 0..<12 {
            let before = text

            // * ... ; rep from * N times   (and "repeat from *")
            text = expandPattern(text, pattern: #"\*\s*([^*;]+?)\s*;\s*rep(?:eat)?\s+from\s*\*\s*(\d+)\s*(?:times)?"#,
                                 notes: &notes) { inner, count in
                Array(repeating: inner, count: count).joined(separator: ", ")
            }
            // * ... * rep N times / * ... * N times
            text = expandPattern(text, pattern: #"\*\s*([^*]+?)\s*\*\s*(?:rep(?:eat)?\s*(?:from\s*\*\s*)?)?(\d+)\s*(?:times)?"#,
                                 notes: &notes) { inner, count in
                Array(repeating: inner, count: count).joined(separator: ", ")
            }
            // ( ... ) x4 / ( ... ) ×4 / ( ... ) 4 times ; same for [ ... ]
            text = expandPattern(text, pattern: #"[\(\[]([^\(\)\[\]]+)[\)\]]\s*(?:[x×\*]\s*(\d+)|(\d+)\s*times)"#,
                                 notes: &notes) { inner, count in
                Array(repeating: inner, count: count).joined(separator: ", ")
            }

            if text == before { break }
            if text.count > 4000 {
                notes.append("重複次數太多，只展開前段計算。")
                break
            }
        }

        if text.range(of: #"rep(?:eat)?\s+from\s*\*\s+to\s+end"#, options: .regularExpression) != nil {
            notes.append("「rep from * to end」重複到行尾：次數取決於剩餘針數，針數計算只含寫出的段落一次。")
            text = replacing(text, pattern: #";?\s*rep(?:eat)?\s+from\s*\*\s+to\s+end"#, with: "")
        }
        // Leftover repeat markers are structural noise for tokenizing.
        text = text.replacingOccurrences(of: "*", with: " ")
        return text
    }

    private static func expandPattern(
        _ text: String,
        pattern: String,
        notes: inout [String],
        build: (String, Int) -> String
    ) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return text
        }
        var result = text
        // Replace one match at a time from the end so ranges stay valid.
        let matches = regex.matches(in: result, range: NSRange(result.startIndex..., in: result))
        for match in matches.reversed() {
            guard match.numberOfRanges >= 3,
                  let fullRange = Range(match.range, in: result),
                  let innerRange = Range(match.range(at: 1), in: result) else { continue }
            // Count is group 2, or group 3 for the "(…) N times" alternative.
            var count: Int?
            for group in 2..<match.numberOfRanges {
                if let range = Range(match.range(at: group), in: result),
                   let value = Int(result[range]) {
                    count = value
                    break
                }
            }
            guard let count, count > 0 else { continue }
            let capped = min(count, 100)
            let inner = String(result[innerRange]).trimmingCharacters(in: .whitespaces)
            notes.append("「\(inner)」×\(capped) 已展開計算")
            result.replaceSubrange(fullRange, with: build(inner, capped))
        }
        return result
    }

    // MARK: Tokenizing

    private static func tokenize(_ expanded: String) -> [DecodedToken] {
        // Words split on whitespace / commas / semicolons / colons / parens.
        let words = expanded
            .components(separatedBy: CharacterSet(charactersIn: " \t\n,;:()[]"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        var tokens: [DecodedToken] = []
        var index = 0
        while index < words.count {
            let word = words[index]
            let lower = word.lowercased()

            // "sl st" / "sl-st" written as two words.
            if lower == "sl", index + 1 < words.count, words[index + 1].lowercased() == "st" {
                tokens.append(DecodedToken(raw: "sl st", term: StitchDictionary.term(for: "sl-st"),
                                           count: 1, isStructural: false))
                index += 2
                continue
            }

            if let (term, count) = matchTerm(lower) {
                var effectiveCount = count
                // "sc in next 3 sts" / "dc in each of next 5 sts" -> count from lookahead.
                if count == 1, let lookahead = nextStitchCount(words, from: index + 1) {
                    effectiveCount = lookahead.count
                    tokens.append(DecodedToken(raw: word, term: term,
                                               count: effectiveCount, isStructural: false))
                    index = lookahead.nextIndex
                    continue
                }
                // Spaced count: "ch 3", "CO 48", "bo 3", "k 2".
                if count == 1, index + 1 < words.count,
                   let spaced = Int(words[index + 1]), spaced > 0,
                   term.consumes != 0 || term.produces != 0 {
                    effectiveCount = spaced
                    tokens.append(DecodedToken(raw: "\(word) \(spaced)", term: term,
                                               count: effectiveCount, isStructural: false))
                    index += 2
                    continue
                }
                tokens.append(DecodedToken(raw: word, term: term,
                                           count: effectiveCount, isStructural: false))
                index += 1
                continue
            }

            if structuralWords.contains(lower) || Int(lower) != nil {
                tokens.append(DecodedToken(raw: word, term: nil, count: 1, isStructural: true))
            } else {
                tokens.append(DecodedToken(raw: word, term: nil, count: 1, isStructural: false))
            }
            index += 1
        }
        for index in tokens.indices {
            tokens[index].id = "\(index)-\(tokens[index].raw)"
        }
        return tokens
    }

    /// Matches "k2tog", "k2" (k ×2), "ch-3" (ch ×3), "2sc" (sc ×2), "c4f" (cable).
    private static func matchTerm(_ lower: String) -> (StitchTerm, Int)? {
        let cleaned = lower.replacingOccurrences(of: "-", with: "-")
        // Cable: c4f / c6b consumes and produces the same number.
        if let match = firstMatch(in: cleaned, pattern: #"^c(\d+)[fb]$"#),
           let width = Int(match.groups[0]) {
            let cable = StitchTerm(cleaned, english: "cable \(width) \(cleaned.hasSuffix("f") ? "front" : "back")",
                                   zhTW: "麻花針（\(width) 針交錯）",
                                   detail: "把 \(width / 2) 針滑到麻花針上暫放\(cleaned.hasSuffix("f") ? "前方" : "後方")，織後半，再織暫放的針。",
                                   consumes: width, produces: width)
            return (cable, 1)
        }
        // Leading count: "2sc", "3dc".
        if let match = firstMatch(in: cleaned, pattern: #"^(\d+)([a-z][a-z\-]*)$"#),
           let count = Int(match.groups[0]),
           let term = StitchDictionary.term(for: match.groups[1]) {
            return (term, count)
        }
        // Longest abbreviation + optional trailing count: "k2tog", "k2", "ch3", "bo3".
        for (key, term) in StitchDictionary.lookup {
            if cleaned == key { return (term, 1) }
            if cleaned.hasPrefix(key) {
                let rest = String(cleaned.dropFirst(key.count))
                if let count = Int(rest), count > 0 { return (term, count) }
                if rest.hasPrefix("-"), let count = Int(rest.dropFirst()), count > 0 {
                    return (term, count)
                }
            }
        }
        return nil
    }

    /// After a stitch word: "in next 3 sts", "in each of next 5 sts", "in next st".
    private static func nextStitchCount(_ words: [String], from start: Int)
        -> (count: Int, nextIndex: Int)? {
        let lowered = words.map { $0.lowercased() }
        var i = start
        guard i < lowered.count, lowered[i] == "in" else { return nil }
        i += 1
        if i < lowered.count, lowered[i] == "each" {
            i += 1
            if i < lowered.count, lowered[i] == "of" { i += 1 }
        }
        guard i < lowered.count, lowered[i] == "next" else { return nil }
        i += 1
        if i < lowered.count, let number = Int(lowered[i]) {
            i += 1
            if i < lowered.count, ["st", "sts", "stitch", "stitches"].contains(lowered[i]) { i += 1 }
            return (number, i)
        }
        if i < lowered.count, ["st", "sts"].contains(lowered[i]) {
            return (1, i + 1)
        }
        return nil
    }

    // MARK: Regex helpers

    private struct RegexMatch {
        let groups: [String]
        let remainder: String
    }

    private static func firstMatch(in text: String, pattern: String) -> RegexMatch? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let fullRange = Range(match.range, in: text) else { return nil }
        var groups: [String] = []
        for group in 1..<match.numberOfRanges {
            if let range = Range(match.range(at: group), in: text) {
                groups.append(String(text[range]))
            } else {
                groups.append("")
            }
        }
        var remainder = text
        remainder.removeSubrange(fullRange)
        return RegexMatch(groups: groups, remainder: remainder)
    }

    private static func replacing(_ text: String, pattern: String, with replacement: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return text
        }
        return regex.stringByReplacingMatches(
            in: text, range: NSRange(text.startIndex..., in: text), withTemplate: replacement)
    }
}

// MARK: - UI

/// Sheet shown when a token chip or a word on the PDF is tapped.
struct DecoderSheetItem: Identifiable {
    let id = UUID()
    let token: DecodedToken
    let line: String?
}

struct TokenExplanationView: View {
    let token: DecodedToken
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let term = token.term {
                Text("\(token.raw) — \(term.zhTW)")
                    .font(.title3.bold())
                Text(term.english)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(term.detail)
                    .font(.body)
                Label(term.stitchChangeText + (token.count > 1 ? "；這次共做 \(token.count) 次" : ""),
                      systemImage: "number")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let warning = term.usUkWarning {
                    Label(warning, systemImage: "exclamationmark.triangle.fill")
                        .font(.subheadline)
                        .foregroundStyle(.orange)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                }
            } else if token.isStructural {
                Text("\(token.raw) — 指示用語").font(.title3.bold())
                Text("這是織圖的指示詞（位置／順序），本身不是針法，不改變針數。")
            } else {
                Text("\(token.raw) — 未知縮寫").font(.title3.bold()).foregroundStyle(.red)
                Text("字典裡沒有這個縮寫，可能是設計師自創的針法。以織圖 key 為準：查織圖開頭的 Abbreviations／Key 說明表。")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DecoderSheetView: View {
    let item: DecoderSheetItem
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    TokenExplanationView(token: item.token)
                    if let line = item.line, !line.isEmpty {
                        Divider()
                        Text("所在行").font(.headline)
                        Text(line).font(.body.monospaced()).textSelection(.enabled)
                        let decoded = StitchDecoder.decode(line)
                        if !decoded.knownTokens.isEmpty {
                            Text("整行針數：用掉 \(decoded.totalConsumes) → 留下 \(decoded.totalProduces)（淨 \(decoded.netChange >= 0 ? "+" : "")\(decoded.netChange)）"
                                 + (decoded.hasUnknownCounts ? "，含未知針法僅供參考" : ""))
                                .font(.subheadline.bold())
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle("針法解碼")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct StitchDecoderView: View {
    @Binding var line: String
    @Binding var terminology: CrochetTerminology
    var onSelectToken: (DecodedToken) -> Void
    @State private var selectedTokenID: String?

    private var decoded: DecodedLine { StitchDecoder.decode(line) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("針法解碼", systemImage: "text.magnifyingglass").font(.headline)
                Spacer()
                Picker("鉤針用語", selection: $terminology) {
                    ForEach(CrochetTerminology.allCases) { term in
                        Text(term.rawValue).tag(term)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 110)
                .accessibilityLabel("鉤針美式或英式用語")
            }
            Text("點 PDF 上的縮寫，或貼上一行到這裡，點每個標籤看中文解釋。")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField("例：Row 2 (RS): k2, (p2, k2) x4, ssk",
                      text: $line, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .accessibilityLabel("要解碼的織圖行")
                .onChange(of: line) { selectedTokenID = nil }

            if !line.trimmingCharacters(in: .whitespaces).isEmpty {
                chipFlow
                summary
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var chipFlow: some View {
        FlowLayout(spacing: 6) {
            ForEach(decoded.tokens) { token in
                Button {
                    selectedTokenID = token.id
                    onSelectToken(token)
                } label: {
                    Text(token.count > 1 && token.term != nil
                         && !(token.raw.last?.isNumber ?? false)
                         ? "\(token.raw) ×\(token.count)" : token.raw)
                        .font(.body.monospaced())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(chipColor(token), in: Capsule())
                        .foregroundStyle(token.isStructural ? .secondary : .primary)
                        .overlay(
                            Capsule().stroke(
                                selectedTokenID == token.id ? Color.accentColor : .clear,
                                lineWidth: 2))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(token.raw)，\(token.term?.zhTW ?? (token.isStructural ? "指示用語" : "未知縮寫"))")
                .accessibilityHint("點開看解釋")
            }
        }
    }

    private func chipColor(_ token: DecodedToken) -> Color {
        if token.isUnknown { return Color.red.opacity(0.18) }
        if token.isStructural { return Color(.tertiarySystemFill) }
        if token.term?.usUkWarning != nil { return Color.orange.opacity(0.25) }
        return Color.accentColor.opacity(0.16)
    }

    @ViewBuilder
    private var summary: some View {
        let result = decoded
        VStack(alignment: .leading, spacing: 4) {
            if !result.knownTokens.isEmpty {
                Text("針數：用掉 \(result.totalConsumes) 針 → 留下 \(result.totalProduces) 針"
                     + "（淨變化 \(result.netChange >= 0 ? "+" : "")\(result.netChange)）"
                     + (result.hasUnknownCounts ? "，含未知針法，僅供參考" : ""))
                    .font(.subheadline.bold())
            }
            if let expected = result.expectedTotal {
                let matches = expected == result.totalProduces && !result.hasUnknownCounts
                Text(matches
                     ? "✓ 與織圖標示的 \(expected) 針相符"
                     : "織圖標示共 \(expected) 針，與上面算出的留下針數對照看看")
                    .font(.caption)
                    .foregroundStyle(matches ? .green : .secondary)
            }
            ForEach(Array(result.expansionNotes.enumerated()), id: \.offset) { _, note in
                Text(note).font(.caption).foregroundStyle(.secondary)
            }
            if !result.unknownTokens.isEmpty {
                Text("未知縮寫：\(result.unknownTokens.map { $0.raw }.joined(separator: ", ")) — 以織圖 key 為準。")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            if terminology == .uk {
                Text("目前選英式（UK）鉤針用語：dc = 短針、tr = 長針、htr = 中長針，與美式不同，橘色標籤點開看對照。")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
    }
}

/// Simple wrapping layout for token chips.
struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth == .infinity ? x : maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
