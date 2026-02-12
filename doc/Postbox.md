# Postbox/Sources 文件分类说明

> 覆盖目录：`submodules/Postbox/Sources`
> 生成日期：2026-02-06
> 说明：以下文件路径均相对 `submodules/Postbox/Sources`。

Postbox 是本地存储与索引的核心模块，整体结构可以理解为：**ValueBox/Database 提供持久化基础，Table 负责写入与索引，View 负责按业务维度组织查询与增量更新**。本文档按职责分层分类所有文件，便于从“核心运行时 → 存储基础 → 领域模型 → 持久化表 → 视图层 → 媒体资源 → 升级迁移 → 运维服务”的路径理解代码结构。

## 1. 核心运行时与事务调度
Postbox 的入口与运行时骨架，负责事务边界、更新合并、视图订阅与日志追踪，是读写两条路径的枢纽。

- `Postbox.swift`
- `PostboxAccess.swift`
- `PostboxTransaction.swift`
- `ViewTracker.swift`
- `PostboxLogging.swift`
- `SeedConfiguration.swift`

## 2. 存储引擎与数据库基础
提供底层 KV/SQLite 抽象、表基类、元信息与文件级工具，决定数据如何落盘与读写性能特性。

- `ValueBox.swift`
- `ValueBoxKey.swift`
- `SqliteValueBox.swift`
- `Database.swift`
- `Table.swift`
- `MetadataTable.swift`
- `MappedFile.swift`
- `StorageBox/StorageBox.swift`
- `TempBox.swift`
- `FileSize.swift`
- `Hash.swift`

## 3. 编码/序列化与通用工具
Postbox 的编码协议与适配层，同时包含若干通用数据结构与索引辅助工具，用于内存组织与高效查找。

- `Coding.swift`
- `StringIndexTokens.swift`
- `SimpleSet.swift`
- `SimpleDictionary.swift`
- `OrderedList.swift`
- `RedBlackTree.swift`
- `BinarySearch.swift`
- `OrderStatisticTable.swift`
- `Utils/PostboxCodingAdapter.swift`
- `Utils/Decoder/AdaptedPostboxDecoder.swift`
- `Utils/Decoder/AdaptedPostboxKeyedDecodingContainer.swift`
- `Utils/Decoder/AdaptedPostboxSingleValueDecodingContainer.swift`
- `Utils/Decoder/AdaptedPostboxUnkeyedDecodingContainer.swift`
- `Utils/Encoder/AdaptedPostboxEncoder.swift`
- `Utils/Encoder/AdaptedPostboxKeyedEncodingContainer.swift`
- `Utils/Encoder/AdaptedPostboxSingleValueEncodingContainer.swift`
- `Utils/Encoder/AdaptedPostboxUnkeyedEncodingContainer.swift`

## 4. 核心数据模型与领域类型
面向业务的基础类型（消息、Peer、集合、状态结构等），是表与视图共同依赖的领域语义层。

- `AdditionalMessageHistoryViewData.swift`
- `CachedPeerData.swift`
- `ChatListHole.swift`
- `ChatListViewState.swift`
- `ChatLocation.swift`
- `InitialMessageHistoryData.swift`
- `IntermediateMessage.swift`
- `ItemCollection.swift`
- `Message.swift`
- `MessageHistoryAnchorIndex.swift`
- `MessageHistoryOperation.swift`
- `MessageHistoryViewEntryAttributes.swift`
- `MessageHistoryViewState.swift`
- `OrderedItemListEntry.swift`
- `Peer.swift`
- `PeerChatInterfaceState.swift`
- `PeerChatListInclusion.swift`
- `PeerChatTopIndexableMessageIds.swift`
- `PeerGroup.swift`
- `PeerNameIndexRepresentation.swift`
- `PeerNotificationSettings.swift`
- `PeerPresence.swift`
- `PeerReadState.swift`
- `PinnedItemId.swift`
- `PreferencesEntry.swift`
- `RenderedPeer.swift`

## 5. 表层持久化（Tables / Indexes）
Table 层是“写路径”的核心：把模型写入 ValueBox，维护索引与辅助表，为 View 层查询提供结构化数据。

### 5.1 消息历史 / 标签 / 索引
覆盖消息存储、索引、标签、线程与同步状态，是历史消息与筛选能力的基础。

- `GlobalMessageHistoryTagsTable.swift`
- `GlobalMessageIdsTable.swift`
- `InvalidatedMessageHistoryTagsSummaryTable.swift`
- `LocalMessageHistoryTagsTable.swift`
- `MessageCustomTagHoleIndexTable.swift`
- `MessageCustomTagIdTable.swift`
- `MessageCustomTagTable.swift`
- `MessageCustomTagWithTagHoleIndexTable.swift`
- `MessageCustomTagWithTagTable.swift`
- `MessageGloballyUniqueIdTable.swift`
- `MessageHistoryFailedTable.swift`
- `MessageHistoryHoleIndexTable.swift`
- `MessageHistoryIndexTable.swift`
- `MessageHistoryMetadataTable.swift`
- `MessageHistoryReadStateTable.swift`
- `MessageHistorySynchronizeReadStateTable.swift`
- `MessageHistoryTable.swift`
- `MessageHistoryTagsSummaryTable.swift`
- `MessageHistoryTagsTable.swift`
- `MessageHistoryTextIndexTable.swift`
- `MessageHistoryThreadHoleIndexTable.swift`
- `MessageHistoryThreadsTable.swift`
- `MessageHistoryUnsentTable.swift`
- `MessageMediaTable.swift`
- `MessageThreadIndexTable.swift`
- `TimestampBasedMessageAttributesTable.swift`
- `TimestampBasedMessageAttributesIndexTable.swift`

### 5.2 ChatList 与列表索引
管理会话列表与洞（holes）索引，提供列表排序与增量更新能力。

- `ChatListTable.swift`
- `ChatListIndexTable.swift`
- `AdditionalChatListItemsTable.swift`

### 5.3 Peer / 通知 / 状态
维护 Peer 基础信息、通知设置、状态与相关索引，支撑会话展示与通知逻辑。

- `PeerTable.swift`
- `PeerPresenceTable.swift`
- `PeerNotificationSettingsTable.swift`
- `PeerNotificationSettingsBehaviorTable.swift`
- `PeerNotificationSettingsBehaviorIndexTable.swift`
- `PeerChatInterfaceStateTable.swift`
- `PeerChatStateTable.swift`
- `PeerChatThreadInterfaceStateTable.swift`
- `PeerThreadCombinedStateTable.swift`
- `PeerTimeoutPropertiesTable.swift`
- `PeerNameIndexTable.swift`
- `ReverseAssociatedPeerTable.swift`
- `ReverseIndexReferenceTable.swift`

### 5.4 ItemCollection 与有序列表
面向集合与列表的持久化结构，支持排序、索引与集合级访问。

- `ItemCollectionInfoTable.swift`
- `ItemCollectionItemTable.swift`
- `OrderedItemListTable.swift`
- `OrderedItemListIndexTable.swift`
- `UnorderedItemListTable.swift`

### 5.5 缓存 / 偏好 / Notice / Keychain
负责轻量缓存与偏好设置、Notice/Keychain 等非消息主体数据的持久化。

- `PreferencesTable.swift`
- `ItemCacheTable.swift`
- `ItemCacheMetaTable.swift`
- `NoticeTable.swift`
- `KeychainTable.swift`
- `RatingTable.swift`
- `CachedPeerDataTable.swift`

### 5.6 联系人相关
用于联系人存储与导入信息记录。

- `ContactTable.swift`
- `DeviceContactImportInfoTable.swift`

### 5.7 操作日志与待处理任务
记录待处理动作、操作日志与合并索引，支持异步动作与恢复。

- `PendingMessageActionsTable.swift`
- `PendingMessageActionsMetadataTable.swift`
- `PendingPeerNotificationSettingsIndexTable.swift`
- `PeerOperationLogTable.swift`
- `PeerOperationLogMetadataTable.swift`
- `PeerMergedOperationLogIndexTable.swift`

### 5.8 统计类表
用于群组统计等聚合数据持久化。

- `GroupMessageStatsTable.swift`
- `InvalidatedGroupMessageStatsTable.swift`

## 6. 视图层（Views）
View 层是“读路径”的核心：在 Table 之上组织查询与增量更新，提供业务友好的数据切片。

### 6.1 视图框架与组合
定义视图键与组合视图基础能力，是 View 系统的骨架。

- `Views.swift`
- `PostboxView.swift`
- `PostboxStateView.swift`

### 6.2 ChatList 相关视图
提供会话列表、索引与列表洞的读取视图。

- `ChatListView.swift`
- `ChatListIndexView.swift`
- `ChatListHolesView.swift`
- `AllChatListHolesView.swift`
- `AdditionalChatListItemsView.swift`

### 6.3 消息历史与标签视图
面向消息历史、标签、线程与消息级读取视图，支撑消息列表与筛选展示。

- `MessageHistoryView.swift`
- `MessageHistoryHolesView.swift`
- `MessageHistoryTagSummaryView.swift`
- `MessageHistoryThreadIndexView.swift`
- `MessageHistorySavedMessagesIndexView.swift`
- `MessageHistorySavedMessagesStatsView.swift`
- `MessageGroupView.swift`
- `MessageView.swift`
- `MessagesView.swift`
- `MessageOfInterestHolesView.swift`
- `TimestampBasedMessageAttributesView.swift`
- `TopChatMessageView.swift`
- `GlobalMessageTagsView.swift`
- `LocalMessageTagsView.swift`
- `HistoryTagInfoView.swift`
- `InvalidatedMessageHistoryTagSummariesView.swift`
- `MutableMessageHistoryCustomTagSummariesView.swift`

### 6.4 Peer / 状态 / 通知视图
读取 Peer 相关信息、状态与通知配置，用于会话与个人信息展示。

- `PeerView.swift`
- `MutableBasicPeerView.swift`
- `PeerPresencesView.swift`
- `PeerNotificationSettingsView.swift`
- `PeerNotificationSettingsBehaviorTimestampView.swift`
- `PendingPeerNotificationSettingsView.swift`
- `PeerChatStateView.swift`
- `PeerTimeoutAttributesView.swift`
- `MutablePeerChatInclusionView.swift`
- `MultiplePeersView.swift`
- `ChatInterfaceStateView.swift`

### 6.5 联系人视图
联系人列表与单条联系关系判断的读取视图。

- `ContactPeerIdsView.swift`
- `ContactPeersView.swift`
- `IsContactView.swift`

### 6.6 ItemCollection 与有序列表视图
集合与有序列表的读取视图，配合 Table 层提供集合级访问。

- `ItemCollectionsView.swift`
- `ItemCollectionIdsView.swift`
- `ItemCollectionInfoView.swift`
- `ItemCollectionInfosView.swift`
- `OrderedItemListView.swift`

### 6.7 偏好 / 缓存 / Notice 视图
读取偏好设置、缓存条目与本地 notice 的视图。

- `PreferencesView.swift`
- `CachedPeerDataView.swift`
- `CachedItemView.swift`
- `MutableLocalNoticeEntryView.swift`

### 6.8 待处理与同步相关视图
聚合待处理动作、失败/删除/未发送消息、未读计数与同步状态等视图。

- `PendingMessageActionsView.swift`
- `PendingMessageActionsSummaryView.swift`
- `FailedMessagesView.swift`
- `DeletedMessagesView.swift`
- `UnreadMessageCountsView.swift`
- `UnsentMessageHistoryView.swift`
- `UnsentMessageIndicesView.swift`
- `SynchronizePeerReadStatesView.swift`
- `SynchronizeGroupMessageStatsView.swift`
- `PeerMergedOperationLogView.swift`

## 7. 媒体资源子系统
Media 定义媒体模型，MediaBox 管理资源文件、缓存与访问上下文，支撑媒体下载与存储。

- `Media.swift`
- `MediaBox.swift`
- `MediaBoxFile.swift`
- `MediaBoxFileContext.swift`
- `MediaBoxFileContextV2Impl.swift`
- `MediaBoxFileManager.swift`
- `MediaBoxFileMap.swift`
- `MediaResource.swift`
- `MediaResourceStatus.swift`
- `SharedAccountMediaManager.swift`

## 8. 升级与迁移
数据库版本升级入口与各版本迁移实现，确保 Postbox 数据结构的演进与兼容。

- `Upgrades.swift`
- `PostboxUpgrade_12to13.swift`
- `PostboxUpgrade_13to14.swift`
- `PostboxUpgrade_14to15.swift`
- `PostboxUpgrade_15to16.swift`
- `PostboxUpgrade_16to17.swift`
- `PostboxUpgrade_17to18.swift`
- `PostboxUpgrade_18to19.swift`
- `PostboxUpgrade_19to20.swift`
- `PostboxUpgrade_20to21.swift`
- `PostboxUpgrade_21to22.swift`
- `PostboxUpgrade_22to23.swift`
- `PostboxUpgrade_23to24.swift`
- `PostboxUpgrade_24to25.swift`

## 9. 运维 / 服务与维护
运行期维护与跨进程/清理相关逻辑，保障稳定性与资源回收。

- `TimeBasedCleanup.swift`
- `IpcPipe.swift`
