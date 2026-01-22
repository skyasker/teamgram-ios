# Premium 功能删除设计文档

**日期：** 2026-01-22
**目标：** 彻底删除 Premium 业务相关代码，就像从未开发过此功能一样

## 需求概述

- 保留 `isPremium` 字段（服务器返回需要解析），但所有功能表现为已解锁
- 完全移除 Premium UI 元素（徽章、星星、升级按钮）
- 一并删除 Boost、Gift 等相关功能
- 使用 Premium 级别的限制值（如 20 个文件夹、4GB 文件等）

## 实施方案：渐进式清理

分四个阶段进行，每阶段可独立验证构建。

---

## 阶段一：删除 Premium 专用模块

### 步骤 1.1 - 删除目录

```bash
rm -rf submodules/TelegramUI/Components/Premium/
rm -rf submodules/TelegramUI/Components/PremiumPeerShortcutComponent/
rm -rf submodules/TelegramUI/Components/PremiumLockButtonSubtitleComponent/
rm -rf submodules/TelegramUI/Components/PremiumGiftAttachmentScreen/
```

### 步骤 1.2 - 更新 BUILD 文件

- 从 `submodules/TelegramUI/BUILD` 移除对上述模块的依赖
- 从 `submodules/DrawingUI/BUILD` 移除 `PremiumUI` 依赖
- 检查并更新其他引用这些模块的 BUILD 文件

### 步骤 1.3 - 删除独立 Premium 文件

```bash
rm submodules/TelegramCore/Sources/State/PremiumRequiredToContact.swift
rm submodules/TelegramCore/Sources/SyncCore/SyncCore_PremiumPromoConfiguration.swift
rm submodules/TelegramCore/Sources/State/ManagedPremiumPromoConfigurationUpdates.swift
rm submodules/TelegramUI/Sources/ChatPremiumRequiredInputPanelNode.swift
rm submodules/TelegramUI/Components/AvatarEditorScreen/Sources/PremiumAlertController.swift
rm submodules/TelegramUI/Components/EntityKeyboard/Sources/PremiumBadgeView.swift
```

### 步骤 1.4 - 在 RemovedFeaturePlaceholders.swift 添加 stub

- 添加空的 `PremiumIntroScreen` stub
- 添加空的 `PremiumGiftScreen` stub
- 添加其他必要的占位符

**验证点：** 运行构建命令，修复编译错误

---

## 阶段二：简化限制检查

### 步骤 2.1 - 修改 UserLimitsConfiguration.swift

将所有获取限制值的方法改为始终返回 Premium 级别值：

```swift
// 修改前
public var maxPinnedChatCount: Int32 {
    return isPremium ? premiumValue : defaultValue
}

// 修改后
public var maxPinnedChatCount: Int32 {
    return premiumValue  // 始终返回 Premium 值
}
```

### 步骤 2.2 - 简化 Premium.swift

`submodules/AccountContext/Sources/Premium.swift`
- 移除 `PremiumIntroSource` 枚举（或保留空枚举）
- 移除 `PremiumConfiguration` 中的购买相关逻辑
- 保留必要的类型定义供编译通过

### 步骤 2.3 - 移除 Premium 检查分支

在以下文件中，将 `if isPremium` 条件简化：
- `ChatListFilterPresetController.swift` - 文件夹数量限制
- `TogglePeerChatPinned.swift` - 置顶聊天限制
- `ShareController.swift` - 分享限制
- `StickerManagement.swift` - 贴纸包限制

### 步骤 2.4 - 移除 NonPremiumMessageAttribute

```bash
rm submodules/TelegramCore/Sources/SyncCore/SyncCore_NonPremiumMessageAttribute.swift
```

更新相关引用，移除对此属性的处理。

**验证点：** 运行构建命令，确保限制相关逻辑正常

---

## 阶段三：清理 UI 引用

### 步骤 3.1 - 移除 Premium 徽章显示

| 文件 | 修改内容 |
|------|----------|
| `ChatListItem.swift` | 移除用户名旁的 Premium 星星图标渲染 |
| `ChatListItemStrings.swift` | 移除 Premium 相关字符串处理 |
| `ContactsPeerItem.swift` | 移除联系人列表中的 Premium 标识 |
| `ItemListPeerItem.swift` | 移除列表项中的 Premium 图标 |
| `ChatTitleView.swift` | 移除聊天标题的 Premium 徽章 |
| `ChatAvatarNavigationNode.swift` | 移除头像旁的 Premium 标识 |
| `PeerInfoHeaderNode.swift` | 移除个人资料页的 Premium 显示 |

### 步骤 3.2 - 移除升级入口和提示

| 文件 | 修改内容 |
|------|----------|
| `SettingsController.swift` | 移除 "Telegram Premium" 菜单项 |
| `ChatEmptyNode.swift` | 移除空聊天页的 Premium 提示 |
| `AttachmentPanel.swift` | 移除 "Gift Premium" 附件选项 |
| `ReactionContextNode.swift` | 移除反应选择中的 Premium 提示 |
| `EmojiPagerContentComponent.swift` | 移除表情键盘的 Premium 锁定提示 |

### 步骤 3.3 - 移除 Boost 相关 UI

| 文件 | 修改内容 |
|------|----------|
| `BoostLevelHeaderItem.swift` | 删除整个文件 |
| `BoostHeaderItem.swift` | 删除整个文件 |
| `ChannelStatsController.swift` | 移除 Boost 统计相关代码 |
| `PeerInfoScreen.swift` | 移除 Boost 入口按钮 |

**验证点：** 运行构建，检查 UI 是否正常显示

---

## 阶段四：清理资源文件

### 步骤 4.1 - 删除 Premium 图片资源

```bash
rm -rf submodules/TelegramUI/Images.xcassets/Premium/
rm -rf submodules/TelegramUI/Images.xcassets/Chat\ List/PeerPremiumIcon.imageset/
rm -rf submodules/TelegramUI/Images.xcassets/Peer\ Info/PremiumIcon.imageset/
rm -rf submodules/TelegramUI/Images.xcassets/Item\ List/PremiumIcon.imageset/
rm -rf submodules/TelegramUI/Images.xcassets/Chat/Empty\ Chat/PremiumRequiredIcon.imageset/
rm -rf submodules/TelegramUI/Images.xcassets/Chat/Input/Media/EntityInputPremiumIcon.imageset/
```

### 步骤 4.2 - 删除 Premium 动画资源

扫描并删除 `Animations/` 目录下的 Premium 相关 JSON 动画文件

### 步骤 4.3 - 清理 PresentationResourceKey

`submodules/TelegramPresentationData/Sources/Resources/PresentationResourceKey.swift`
- 移除 Premium 相关的资源 key 定义

### 步骤 4.4 - 清理本地化字符串

`Telegram/Telegram-iOS/en.lproj/Localizable.strings`
- 移除所有 `Premium.` 前缀的字符串
- 移除所有 `Boost.` 前缀的字符串
- 移除 Gift Premium 相关字符串

### 步骤 4.5 - 删除 Xcode Scheme 文件

```bash
rm Telegram/Telegram.xcodeproj/xcshareddata/xcschemes/PremiumUI.xcscheme
rm Telegram/Telegram.xcodeproj/xcshareddata/xcschemes/PremiumStarComponent.xcscheme
rm Telegram/Telegram.xcodeproj/xcshareddata/xcschemes/PremiumPeerShortcutComponent.xcscheme
rm Telegram/Telegram.xcodeproj/xcshareddata/xcschemes/PremiumLockButtonSubtitleComponent.xcscheme
rm Telegram/Telegram.xcodeproj/xcshareddata/xcschemes/PremiumGiftAttachmentScreen.xcscheme
```

**验证点：** 完整构建并运行应用，验证功能正常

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
| 聊天列表 | 用户名显示正常，无 Premium 徽章 |
| 聊天界面 | 可正常发送消息，无 Premium 限制提示 |
| 表情/贴纸 | 所有表情包可用，无锁定提示 |
| 文件夹 | 可创建最多 20 个文件夹（Premium 限制值） |
| 置顶聊天 | 可置顶最多 10 个聊天（Premium 限制值） |
| 设置页面 | 无 Premium 入口，页面正常显示 |
| 个人资料 | 无 Premium 徽章和 Boost 按钮 |

---

## 潜在风险

1. **服务器返回 Premium 相关数据** - 需确保解析不报错，仅忽略不显示
2. **深层依赖** - 某些模块可能有隐藏的 Premium 依赖，需逐步发现修复
3. **消息类型** - Premium Gift 消息等特殊消息类型需要 stub 处理

---

## 预计影响

- 删除文件：约 30-40 个
- 修改文件：约 80-100 个
- 删除代码行：约 5000-8000 行
