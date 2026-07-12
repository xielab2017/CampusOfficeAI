# CampusOfficeAI｜校园私有AI办公室

CampusOfficeAI是一套面向Windows、高校、实验室和科研团队的隐私优先办公自动化框架，连接Hermes Agent、OpenSquilla、校园超算Qwen/DeepSeek、NVIDIA NIM和Obsidian。

> **v0.1-alpha开发者预览版。** 请先在测试电脑使用。在完成单位审批、身份认证、访问控制和安全评估前，不得处理临床、人事、财务及其他受监管数据。

## 核心职责

- Hermes：任务入口、Skill、工具、Profile、定时任务和工作流。
- OpenSquilla：只负责模型路由，不重复承担顶层任务编排。
- 校园超算/NVIDIA NIM：模型推理。
- Obsidian：人工可编辑、可审核、可追溯的长期知识。

## 全新Windows安装

将项目解压到D盘或E盘，用Windows自带PowerShell运行：

```powershell
cd D:\CampusOfficeAI-Installer\CampusOfficeAI\installer
Set-ExecutionPolicy -Scope Process Bypass -Force
.\bootstrap-windows.ps1 -TargetRoot "D:\CampusOfficeAI" -InstallObsidian
```

脚本会安装PowerShell 7和Hermes，并把Hermes程序、数据、Skill和模型缓存指向目标盘。随后打开PowerShell 7运行：

```powershell
hermes setup
hermes doctor
```

复制`config/campus-office-ai.example.json`并填写校园API地址、真实模型ID和Obsidian路径。密钥不得写入JSON。

## 使用示例

```text
使用deploy-campus-office-ai检查当前电脑。
配置文件：D:\CampusOfficeAI\campus-office-ai.json。
先只读预检，列出下载、路径、权限、网络和回滚方案；未经确认不得安装、开放防火墙、注册启动项或索引共享Vault。
```

## 安全边界

1. 受限数据不得降级到校外API。
2. AI生成知识只写入候选区，审核后再进入正式知识库。
3. 邮件发送、文件覆盖与删除必须确认。
4. 不在日志中记录密钥和完整受限提示词。
5. 对外发布前清除校园域名、证书、用户名、模型ID和内部Skill。

## 当前限制

- Alpha版仍需更多Windows 10/11实机测试。
- 上游组件和配置格式可能变化。
- 当前不提供校园身份系统、OAuth或RBAC的通用实现。
- Obsidian多人协同需要结合学校NAS、同步和权限体系另行设计。

## 参与测试

请使用Issue提交Windows版本、目标盘、失败步骤、脱敏日志和期望行为。不要提交API密钥、校园内网地址或敏感材料。
