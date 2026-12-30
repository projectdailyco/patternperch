# PatternPerch — 織圖點字解碼 + 計行

**看不懂的那一行，點一下就懂。** 匯入織圖 PDF，點任何縮寫立刻看繁中
解釋、英文全名、做法、針數變化與 US/UK 鉤針用語警告；高亮帶停在織到的
那一行，大按鈕計行、重複提醒。完全離線、無帳號、無廣告、無追蹤。

定價：免費（範例專案 + 1 個自己的專案）／ **Pro US$7.99 一次買斷**
解鎖無限專案，沒有訂閱。

## 賣點與證據（2026-12-30 研究）

- knitCompanion ~7,000 評分，圖樣標記在 **US$29.99/年** 訂閱後；
  My Row Counter ~4,100 評分，免費版有廣告、Premium 訂閱。
- 2026 新進買斷競品（KnitCounter US$4.99、RowCraft / Row & Repeat
  US$7.99）已佔住「PDF 高亮行 + 計行 + 買斷」，所以那只是入場券。
- 真差異是**解碼層**：中文使用者看英文織圖，點字得繁中白話 + US/UK
  警示（US dc = 長針、UK dc = 短針，讀錯整件變形）+ 整行針數核對。
  競品強在專案管理，沒人做高亮行內點字跨語言解碼。
- 尚未驗證：真人願付 US$7.99 的比例、ASO 關鍵字排名、名稱商標
  （公開搜尋未見同名 App ≠ 可領取，上架前須在 App Store Connect 確認）。

## 已實作

- **PDF 點字解碼**：原生 PDFView（雙指縮放、捲動），點字以
  `selectionForWord(at:)` 取詞、`characterIndex(at:)` 抽整行，跳出解碼
  sheet（解釋 + 所在行 + 整行針數）。掃描圖 PDF 無文字層時明確提示，
  改貼上該行解碼。
- **高亮帶**：黃色帶以頁高比例保存，跟隨縮放/捲動/換頁；「移動高亮」
  模式拖帶、「點字解碼」模式點字，模式切換避免手勢打架。
- **內建範例織圖**：首次開啟自動生成兩頁文字型範例 PDF（羅紋圍巾 +
  鉤針邊 US/UK 警告），所有功能立刻可試；範例不佔免費額度，刪除後
  不會重生。
- **解碼器**（`Decoder.swift`）：~50 個常見縮寫本機字典（繁中 + 英文 +
  用針→留針），token 標籤、重複展開 `(k2,p2) x4` / `*…; rep from * N
  times`、`sc in next 3 sts`、行尾 `(48 sts)` 對照、未知縮寫紅標
  「以織圖 key 為準」、US/UK 橘色警告與切換。
- **專案**：卡片列表、計行大按鈕（Dynamic Type 縮放）、重複提醒、
  線材/針號筆記、深淺色、VoiceOver 標籤。本機 JSON + PDF 複製進
  App 容器，永不上傳；舊版資料格式相容解碼。
- **匯出/匯入**：單專案 JSON（PDF 以 base64 內嵌，檔案自足），
  長按卡片或專案選單匯出，列表選單匯入；匯入永遠產生新專案不覆蓋。
- **StoreKit 2 買斷**（`PurchaseManager.swift`）：產品
  `com.projectdailyco.patternperch.pro`，購買/回復購買/交易監聽/
  entitlement 檢查完整；附 `PatternPerch.storekit` 本機測試設定。
  商品未在 App Store Connect 建立前，付費牆顯示「尚未上架」而非假按鈕。
- **App 圖示**：1024×1024 程式生成（毛線球 + 棒針 + 黃色高亮帶，
  無文字、無透明），已放入 AppIcon asset。
- **隱私**：`PrivacyInfo.xcprivacy`（不追蹤、不收集資料；UserDefaults
  僅存範例已建立旗標）。

## 驗證

- `Tests/run-decoder-tests.sh`：抽出解碼邏輯編譯實跑 **19/19 通過**
  （範例行 22→22、起收針、重複展開、增減針、鉤針 lookahead、麻花針、
  未知標記、US/UK 警告、sl st、rep to end）。
- 全部 Swift 檔 `swiftc -parse` 通過；YAML/JSON/plist 解析通過。
- **尚未驗證**：iOS 完整編譯（需 Codemagic unsigned build，上一版
  原型曾編譯成功，本版新增 PDFView/StoreKit 程式未跑過 Xcode）、
  真機手勢（點字命中率、高亮帶拖動與捲動衝突）、StoreKit 購買流程
  （需 ASC 商品 + 付費開發者帳號簽名）、VoiceOver 實機走查。

## 剩餘缺口（誠實版）

- 未簽名 IPA 不能裝 iPhone；上架需付費 Apple Developer（~NT$3,390/年）、
  ASC 建商品與截圖/文案、名稱與商標確認、審核。
- 解碼器：圖表符號（chart）不解、掃描 PDF 無 OCR、設計師自創縮寫
  只標未知；shell/cluster 等針數可變者為近似。
- 無 iCloud 同步（靠 JSON 匯出備份）、無 Ravelry 同步、單一計行器
  （無多同步計數器）、無 Apple Watch。
- Kill criteria（研究建議）：10 份真實織圖解碼率 <85% 或針數錯誤
  >2% 就停；5 位織英文織圖者 <3 位願每週用並付費就停。
