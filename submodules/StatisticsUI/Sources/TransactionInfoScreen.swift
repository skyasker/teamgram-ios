import Foundation
import Display
import AccountContext
import TelegramCore

final class TransactionInfoScreen: ViewController {
    init(context: AccountContext, peer: EnginePeer, transaction: RevenueStatsTransactionsContext.State.Transaction, openExplorer: @escaping (String) -> Void) {
        let _ = context
        let _ = peer
        let _ = transaction
        let _ = openExplorer
        super.init(navigationBarPresentationData: nil)
    }

    required init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
