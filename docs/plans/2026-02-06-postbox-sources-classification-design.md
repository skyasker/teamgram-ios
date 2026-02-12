# Postbox Sources Classification Design

**Goal:** 将 `submodules/Postbox/Sources` 全量文件按职责分层分类，并为每类提供简明介绍，形成可读的模块导航文档。

**Approach:**
- 以 Postbox 架构为主线，划分为核心运行时、存储引擎、编码工具、领域模型、表层持久化、视图层、媒体子系统、升级迁移、运维服务九大类。
- Table 与 View 进一步按业务域拆分（消息、ChatList、Peer、集合、缓存/偏好、联系人、操作日志、统计），便于定位。
- 所有文件路径均以 `submodules/Postbox/Sources` 为根，确保覆盖完整无遗漏。

**Notes:**
- `OrderStatisticTable.swift` 当前仅含基础导入，仍按工具类占位处理。
- `MetadataTable.swift` 与 `Table.swift` 归入存储基础，强调其作为通用存储基类与元信息表的角色。
