# DebtFlow v1.0 使用教程

状态：v1.0 本地模拟器可用指南  
适用对象：本地 Xcode/Simulator 体验、内部评审、后续测试人员  
重要边界：DebtFlow v1.0 是本地优先的规划工具。它提供估算和计划辅助，不是财务、法律、税务、信用建议，也不连接银行或云账户。

## 1. 启动方式

1. 打开 `/Users/stevenchen/Documents/DebtFlow/DebtFlow.xcodeproj`。
2. 在 Xcode 顶部 scheme 选择 `DebtFlow`。
3. 选择一个 iPhone Simulator，例如 iPhone 17 或 iPhone 15 Pro。
4. 点击 Run。
5. 如果看到中文或英文 onboarding，说明本地化资源已正确加载。

已验证截图：

![中文 onboarding 首屏](/tmp/debtflow-screenshots/debtflow-launch-app.png)

## 2. Onboarding 新手引导

目标：了解 DebtFlow 的基本工作方式，然后进入主界面。

操作步骤：

1. 阅读第一屏说明。
2. 点击底部 `继续`。
3. 依次浏览 3 个步骤。
4. 最后一屏点击完成按钮进入主界面。

预期结果：

- 首次启动显示 onboarding。
- 完成后进入五个主 tab。
- 完成状态会保存在本地，之后重新打开 app 会直接进入主界面。

如果想重新看 onboarding：

- 删除模拟器里的 app，或清理 app container 数据后重新安装。

## 3. 首页 Dashboard

目标：快速查看当前债务总览、可用于还款金额、预计月份、预计利息、进度和近期活动。

已验证截图：

![中文 Dashboard](/tmp/debtflow-screenshots/debtflow-dashboard-padding-wait.png)

主要区域：

- 顶部问候：展示当前计划状态。
- 总债务卡片：展示当前跟踪债务余额总额。
- 指标卡片：展示本月可用于还款金额、预计剩余月份、预计利息和进度。
- 实际进展：展示基于付款记录的近期活动。
- 现金流快照：可进入现金流编辑。

常见操作：

1. 在 Dashboard 查看总览。
2. 找到现金流相关卡片。
3. 点击编辑现金流入口。
4. 修改收入、固定支出、可变支出、应急储备。
5. 保存后回到 Dashboard。

预期结果：

- Dashboard、Plan、Simulation 会使用更新后的现金流。
- 数据写入本地 JSON 存储。

## 4. 计划 Plan

目标：比较还款策略并查看 DebtFlow 建议如何分配可用还款金额。

操作步骤：

1. 点击底部 `计划`。
2. 在策略选择器中切换 Avalanche、Snowball、Custom Priority。
3. 查看推荐卡片和计划摘要。
4. 如果预算不足，页面会显示 underfunded 状态。

预期结果：

- 策略切换会即时刷新建议。
- 选择的策略会保存到本地偏好。
- 回到 Dashboard 或 Profile 后，策略保持一致。

提示：

- Avalanche 通常优先较高 APR。
- Snowball 通常优先较小余额。
- Custom Priority 使用债务条目的 priority 字段。
- 这些只是规划估算，不保证真实还清日期。

## 5. 模拟 Simulation

目标：临时调整额外月还款、应急储备和策略，查看计划变化。

操作步骤：

1. 进入 `计划`。
2. 点击模拟或 scenario 入口。
3. 拖动额外还款 slider。
4. 拖动应急储备 slider。
5. 切换策略。
6. 查看预计月份和预计利息变化。
7. 点击完成返回。

预期结果：

- 模拟结果实时变化。
- 最后一次模拟参数会保存在本地偏好中。
- 下次打开模拟页会恢复上次参数。

注意：

- 模拟不直接修改真实现金流。
- 它用于探索不同还款假设。

## 6. 账户 Accounts

目标：维护债务账户，包括新增、编辑、归档、标记已还清和永久删除。

操作步骤：

1. 点击底部 `账户`。
2. 点击新增按钮。
3. 输入债务名称、类型、余额、原始余额、APR、最低还款、到期日和优先级。
4. 保存。
5. 在账户列表中打开已有债务进行编辑。

可用操作：

- 新增债务。
- 编辑债务。
- 归档债务：保留记录但不参与 active 计划。
- 标记已还清：余额归零并设为 inactive。
- 永久删除：需要确认，删除后不保留该债务记录。

安全提示：

- 永久删除是不可恢复操作。正式测试时建议先用模拟数据验证。

## 7. 记录还款 Payment Tracking

目标：记录一次还款，并更新债务余额和进度。

操作步骤：

1. 进入 `计划`。
2. 点击记录还款入口。
3. 选择债务。
4. 输入金额、日期、类型和备注。
5. 保存。

预期结果：

- 付款记录保存到本地。
- 对应债务余额减少。
- 如果余额变为 0，该债务会标记为 inactive。
- Dashboard 近期活动和 Milestones 会反映新进展。

## 8. 里程碑 Milestones

目标：查看基于当前债务和付款记录动态生成的进度节点。

操作步骤：

1. 点击底部 `里程碑`。
2. 查看已完成、当前、未解锁节点。
3. 记录还款或调整债务后返回该页。

预期结果：

- 首笔还款、25%、50%、75%、债务清零等节点根据本地数据生成。
- 不再显示固定 sample 进度。
- 中文环境下显示中文里程碑文案。

## 9. 我的 Profile

目标：管理本地偏好、通知、导出、隐私和免责声明。

主要区域：

- 规划偏好：策略和货币。
- 通知：总开关、到期日提醒、还款提醒、月度复盘提醒。
- 导出：债务 CSV 和还款 CSV。
- 隐私：说明本地优先和无外部同步。
- 免责声明：说明估算性质。

## 10. 本地通知

操作步骤：

1. 进入 `我的`。
2. 打开通知总开关。
3. 打开需要的提醒类型。
4. 系统弹出通知权限时允许。

预期结果：

- DebtFlow 会根据当前 active 债务和偏好重新排程本地通知。
- 关闭通知会清理 DebtFlow 已排程的本地 pending reminders。

注意：

- 通知是本地通知，不是远程推送。
- 模拟器通知行为可能受系统权限和模拟器状态影响。

## 11. CSV 导出

操作步骤：

1. 进入 `我的`。
2. 找到 `导出` 区域。
3. 点击 `导出债务 CSV` 或 `导出还款 CSV`。
4. 在系统 share sheet 中选择保存或分享位置。

预期结果：

- CSV 文件在本地临时目录生成。
- 用户自己决定保存或分享位置。
- 不会自动上传云端。

## 12. 隐私与免责声明

操作步骤：

1. 进入 `我的`。
2. 点击隐私详情。
3. 点击规划免责声明。

重点：

- 数据本地保存。
- v1.0 不启用银行连接、云账户或远程同步。
- 还款月份、利息和里程碑都是估算。

## 13. 常见测试路径

完整体验建议按这个顺序走：

1. 完成 onboarding。
2. 在 Dashboard 查看当前状态。
3. 到 Accounts 新增一笔小额测试债务。
4. 到 Cash Flow 调整收入和支出。
5. 到 Plan 切换策略。
6. 打开 Simulation，调整额外还款并返回。
7. 记录一笔还款。
8. 查看 Dashboard 近期活动。
9. 查看 Milestones 是否更新。
10. 到 Profile 修改货币或策略。
11. 尝试 CSV 导出。
12. 查看隐私和免责声明。

## 14. 已知限制

- v1.0 不做银行同步。
- v1.0 不做账号登录。
- v1.0 不做云备份。
- v1.0 不做信用评分或贷款推荐。
- SwiftData 迁移尚未评估，当前使用本地 Codable JSON。
- App Store/TestFlight 分发尚未进入正式 release track。

## 15. 故障排查

如果页面显示 localization key：

- 重新 build app。
- 确认 Xcode target 中包含 `Resources/en.lproj/Localizable.strings` 和 `Resources/zh-Hans.lproj/Localizable.strings`。

如果 app 一直显示 onboarding：

- 检查 app 是否保存了 `hasCompletedOnboarding`。
- 删除重装后首次显示 onboarding 属于正常行为。

如果模拟器截图是白屏：

- 等 3 到 5 秒后再截图。
- 首次启动时可能只抓到 launch screen。

如果通知不出现：

- 检查系统通知权限。
- 检查 Profile 通知总开关和具体提醒开关。
- 模拟器通知表现可能不稳定，真机验证更可靠。

如果 CSV 分享没有出现：

- 确认进入 Profile 后等待导出文件生成。
- 重新进入 Profile 或重启 app。

## 16. 推荐补图清单

当前文档已引用 onboarding 和 Dashboard 截图。后续人工 QA 时建议再补：

- Accounts 新增债务表单截图。
- Plan 策略切换截图。
- Simulation slider 截图。
- Payment entry 截图。
- Milestones 动态进度截图。
- Profile 导出 CSV share sheet 截图。
