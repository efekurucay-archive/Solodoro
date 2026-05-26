import StoreKit

@Observable
final class StoreService {
    private(set) var isPremium = false
    private(set) var product: Product?
    private(set) var purchaseError: String?

    static let productID = "com.efekurucay.solodoro.premium.lifetime"

    func loadProducts() async {
        do {
            let products = try await Product.products(for: [Self.productID])
            product = products.first
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    func purchase() async {
        guard let product else { return }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified = verification {
                    await MainActor.run { isPremium = true }
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    func restorePurchases() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID {
                await MainActor.run { isPremium = true }
                return
            }
        }
    }

    func checkEntitlement() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID {
                await MainActor.run { isPremium = true }
                return
            }
        }
    }

    func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID {
                await MainActor.run { isPremium = true }
                await transaction.finish()
            }
        }
    }
}
