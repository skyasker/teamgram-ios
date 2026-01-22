import Foundation
import Display
import TelegramPresentationData
import ItemListUI
import AccountContext
import TelegramCore

final class MonetizationBalanceItem: ListViewItem, ItemListItem {
    let context: AccountContext
    let presentationData: ItemListPresentationData
    let sectionId: ItemListSectionId
    let style: ItemListStyle

    init(context: AccountContext, presentationData: PresentationData, stats: RevenueStats, canWithdraw: Bool, isEnabled: Bool, actionCooldownUntilTimestamp: Int32?, withdrawAction: @escaping () -> Void, sectionId: ItemListSectionId, style: ItemListStyle) {
        let _ = stats
        let _ = canWithdraw
        let _ = isEnabled
        let _ = actionCooldownUntilTimestamp
        let _ = withdrawAction
        self.context = context
        self.presentationData = ItemListPresentationData(presentationData)
        self.sectionId = sectionId
        self.style = style
    }

    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: ListViewItemLayoutParams, synchronousLoads: Bool, previousItem: ListViewItem?, nextItem: ListViewItem?, completion: @escaping (ListViewItemNode, @escaping () -> Void) -> Void) {
        async {
            let node = ListViewItemNode()
            completion(node, {})
        }
    }

    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: ListViewItemLayoutParams, previousItem: ListViewItem?, nextItem: ListViewItem?, animation: ListViewItemUpdateAnimation, completion: @escaping (@escaping () -> Void) -> Void) {
        async {
            completion({})
        }
    }
}
