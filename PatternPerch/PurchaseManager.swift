import Foundation
import StoreKit

/// StoreKit 2 one-time buyout. Free tier: sample project + 1 own project.
/// Pro unlocks unlimited projects. No subscription, ever.
///
/// NOTE: this code is complete but cannot be exercised until the product
/// `com.projectdailyco.patternperch.pro` exists in App Store Connect and the
/// app is signed with a paid developer account. Until then `product` stays
/// nil and the paywall shows a "not available yet" state instead of a fake
/// purchase button.
@MainActor
final class PurchaseManager: ObservableObject {
    static let productID = "com.projectdailyco.patternperch.pro"

    @Published private(set) var product: Product?
    @Published private(set) var isPro = false
    @Published private(set) var isWorking = false
    @Published var errorMessage: String?

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                guard let self else { return }
                if case .verified(let transaction) = update {
                    await transaction.finish()
                }
                await self.refreshEntitlements()
            }
        }
        Task {
            await loadProduct()
            await refreshEntitlements()
        }
    }

    deinit { updatesTask?.cancel() }

    var displayPrice: String { product?.displayPrice ?? "US$7.99" }

    func loadProduct() async {
        do {
            product = try await Product.products(for: [Self.productID]).first
        } catch {
            product = nil
        }
    }

    func refreshEntitlements() async {
        var entitled = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID,
               transaction.revocationDate == nil {
                entitled = true
            }
        }
        isPro = entitled
    }

    func purchase() async {
        guard let product else {
            errorMessage = "商品尚未在 App Store 上架，暫時無法購買。"
            return
        }
        isWorking = true
        defer { isWorking = false }
        do {
            switch try await product.purchase() {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                }
                await refreshEntitlements()
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            errorMessage = "購買失敗：\(error.localizedDescription)"
        }
    }

    func restore() async {
        isWorking = true
        defer { isWorking = false }
        do {
            try await AppStore.sync()
            await refreshEntitlements()
            if !isPro {
                errorMessage = "這個 Apple ID 沒有找到 PatternPerch Pro 購買紀錄。"
            }
        } catch {
            errorMessage = "回復購買失敗：\(error.localizedDescription)"
        }
    }
}
