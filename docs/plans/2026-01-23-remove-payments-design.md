# Payments 功能删除设计文档

**日期：** 2026-01-23
**目标：** 彻底删除 Payments 业务相关代码，就像从未开发过此功能一样

## 需求概述

- 完全删除 Bot Payments（机器人支付）功能
- 完全删除 InAppPurchase（Apple 应用内购买）模块
- 完全删除 Stars（虚拟货币）系统
- 完全删除 Monetization（频道变现）功能
- 支付相关消息完全隐藏，不显示在聊天中
- 保留普通反应功能，仅删除付费反应相关代码

## 删除范围

### 1. 完全删除的模块

| 模块 | 路径 | 说明 |
|------|------|------|
| **InAppPurchaseManager** | `submodules/InAppPurchaseManager/` | Apple StoreKit 集成 |

### 2. 完全删除的 UI 文件

| 文件 | 说明 |
|------|------|
| `StatisticsUI/Sources/MonetizationBalanceItem.swift` | 变现余额组件 |
| `StatisticsUI/Sources/MonetizationIntroScreen.swift` | 变现介绍页 |
| `StatisticsUI/Sources/RevenueWithdrawalController.swift` | 收入提现控制器 |
| `StatisticsUI/Sources/TransactionInfoScreen.swift` | 交易详情页 |

### 3. 完全删除的资源文件

| 路径 | 说明 |
|------|------|
| `Images.xcassets/Bot Payments/` | ApplePay Logo |
| `Images.xcassets/Chat/Message/BotPayment.imageset/` | 支付消息图标 |
| `Images.xcassets/Settings/Menu/EarnStars.imageset/` | 赚取 Stars 图标 |
| `Images.xcassets/Chat/Message/Stars.imageset/` | Stars 消息图标 |
| `Images.xcassets/Ads/MonetizationLogo.imageset/` | 变现 Logo |

### 4. 完全删除的 Legacy 文件

| 文件 | 说明 |
|------|------|
| `LegacyComponents/Sources/TGInvoiceMediaAttachment.m` | 旧版发票附件 |
| `LegacyComponents/PublicHeaders/LegacyComponents/TGInvoiceMediaAttachment.h` | 旧版发票头文件 |

---

## 实施方案：渐进式清理

分四个阶段进行，每阶段可独立验证构建。

---

## 阶段一：删除独立模块和资源

### 步骤 1.1 - 删除模块和资源

```bash
# 删除 InAppPurchaseManager 模块
rm -rf submodules/InAppPurchaseManager/

# 删除图片资源
rm -rf submodules/TelegramUI/Images.xcassets/Bot\ Payments/
rm -rf submodules/TelegramUI/Images.xcassets/Chat/Message/BotPayment.imageset/
rm -rf submodules/TelegramUI/Images.xcassets/Settings/Menu/EarnStars.imageset/
rm -rf submodules/TelegramUI/Images.xcassets/Chat/Message/Stars.imageset/
rm -rf submodules/TelegramUI/Images.xcassets/Ads/MonetizationLogo.imageset/

# 删除 Monetization UI 文件
rm submodules/StatisticsUI/Sources/MonetizationBalanceItem.swift
rm submodules/StatisticsUI/Sources/MonetizationIntroScreen.swift
rm submodules/StatisticsUI/Sources/RevenueWithdrawalController.swift
rm submodules/StatisticsUI/Sources/TransactionInfoScreen.swift

# 删除 Legacy 文件
rm submodules/LegacyComponents/Sources/TGInvoiceMediaAttachment.m
rm submodules/LegacyComponents/PublicHeaders/LegacyComponents/TGInvoiceMediaAttachment.h
```

### 步骤 1.2 - 更新 BUILD 文件

从以下 BUILD 文件中移除 `//submodules/InAppPurchaseManager` 依赖：

- `submodules/TelegramUI/BUILD`
- `submodules/AccountContext/BUILD`
- `submodules/DebugSettingsUI/BUILD`

从 `submodules/StatisticsUI/BUILD` 移除已删除文件的引用。

从 `submodules/LegacyComponents/BUILD` 移除 `TGInvoiceMediaAttachment` 相关引用。

**验证点：** 运行构建命令

---

## 阶段二：清理接口层

### 步骤 2.1 - 清理 ChatPanelInterfaceInteraction

文件：`submodules/ChatPresentationInterfaceState/Sources/ChatPanelInterfaceInteraction.swift`

删除以下属性：
- `openStarsPurchase: (Int64?) -> Void`
- `openMessagePayment: () -> Void`

### 步骤 2.2 - 清理 AccountContext

文件：`submodules/AccountContext/Sources/AccountContext.swift`

删除以下内容：
- `import InAppPurchaseManager`
- `inAppPurchaseManager: InAppPurchaseManager?` 属性
- `StarsSubscriptionConfiguration` 结构体

### 步骤 2.3 - 清理 SharedAccountContext

文件：`submodules/TelegramUI/Sources/SharedAccountContext.swift`

删除以下内容：
- `import InAppPurchaseManager`
- `inAppPurchaseManager` 属性及其初始化代码

### 步骤 2.4 - 修复引用文件

修复以下文件中对已删除接口的引用：

| 文件 | 修改内容 |
|------|----------|
| `ChatControllerLoadDisplayNode.swift` | 删除 `openStarsPurchase`、`openMessagePayment` 实现 |
| `PeerInfoScreen.swift` | 删除相关调用 |
| `ChatRecentActionsController.swift` | 删除相关调用 |
| `PeerSelectionControllerNode.swift` | 删除相关调用 |
| `AttachmentPanel.swift` | 删除相关调用 |

**验证点：** 运行构建命令

---

## 阶段三：清理消息类型和 Stars 系统

### 步骤 3.1 - 删除消息 Action 类型

文件：`submodules/TelegramCore/Sources/SyncCore/SyncCore_TelegramMediaAction.swift`

删除以下 case 及其编解码逻辑：
- `paymentSent(currency: String, totalAmount: Int64, invoiceSlug: String?, isRecurringInit: Bool, isRecurringUsed: Bool)`
- `paymentRefunded(peerId: PeerId, currency: String, totalAmount: Int64, payload: Data?, transactionId: String)`
- `giftStars(currency: String, amount: Int64, count: Int64, cryptoCurrency: String?, cryptoAmount: Int64?, transactionId: String?)`
- `prizeStars(amount: Int64, isUnclaimed: Bool, boostPeerId: PeerId?, transactionId: String?, giveawayMessageId: MessageId?)`

### 步骤 3.2 - 修复消息类型引用

修复以下文件中的 switch 语句：

| 文件 | 修改内容 |
|------|----------|
| `ServiceMessageStrings.swift` | 删除对应 case 分支 |
| `UndoOverlayControllerNode.swift` | 删除对应 case 分支 |

### 步骤 3.3 - 清理 RemovedFeaturePlaceholders

文件：`submodules/AccountContext/Sources/RemovedFeaturePlaceholders.swift`

删除以下内容：
- `StarGift` 结构体
- `StarGiftReference` 结构体
- `EngineConnectedStarRefBotsContext` 结构体
- `ProfileGiftsContext` 类
- `UpdateMessageReaction.stars` 扩展

### 步骤 3.4 - 处理 API 解析层

在 API 消息转换为本地消息类型时，将支付相关 action 转换为 `unknown` 或直接跳过，确保服务器消息不会导致崩溃。

**验证点：** 运行构建命令

---

## 阶段四：清理 UI 入口和本地化

### 步骤 4.1 - 清理 Stars UI 入口

| 文件 | 修改内容 |
|------|----------|
| `ChatListNode.swift` | 删除 `openStars` 调用 |
| `ChatListController.swift` | 删除 Stars 入口 |
| `PeerInfoScreen.swift` | 删除 Stars 相关 UI |
| `ChannelStatsController.swift` | 删除 Stars/变现统计入口 |
| `AttachmentPanel.swift` | 删除 Stars 附件选项 |

### 步骤 4.2 - 清理资源 Key

文件：`submodules/TelegramPresentationData/Sources/Resources/PresentationResourceKey.swift`

删除 Payment/Stars 相关的资源 key 定义。

### 步骤 4.3 - 清理本地化字符串

文件：`Telegram/Telegram-iOS/en.lproj/Localizable.strings`

删除以下前缀的字符串：
- `Payment.` - 支付相关
- `Checkout.` - 结账相关
- `Invoice.` - 发票相关
- `Stars.` - Stars 相关
- `Monetization.` - 变现相关

**验证点：** 完整构建并运行应用

---

## 验证清单

### 构建命令

每个阶段完成后执行：

```bash
python3 build-system/Make/Make.py \
    --cacheDir="/Users/xsun/x/apple/teamgram-ios/tmp/telegram-bazel-cache" \
    build \
    --configurationPath=build-system/template_minimal_development_configuration.json \
    --xcodeManagedCodesigning \
    --buildNumber=100001 \
    --configuration=debug_arm64
```

### 功能验证点

| 功能 | 验证内容 |
|------|----------|
| 聊天列表 | 正常显示，无 Stars 相关入口 |
| 聊天界面 | 正常收发消息，支付消息不显示 |
| 附件面板 | 无 Stars 购买选项 |
| 频道统计 | 无变现/收入入口 |
| 个人资料 | 无 Stars 礼物相关 UI |
| 设置页面 | 无 Stars 相关菜单 |
| 反应功能 | 普通反应正常工作 |

---

## 潜在风险

1. **服务器消息解析** - 删除消息类型后，需确保 API 层能优雅处理未知 action
2. **深层依赖** - Stars 与多个功能耦合，可能有隐藏引用需逐步发现修复
3. **编解码兼容性** - 删除 case 后旧数据库中的消息可能无法解码，需要处理

---

## 预计影响

- 删除文件：约 10-15 个
- 修改文件：约 30-50 个
- 删除代码行：约 3000-5000 行
