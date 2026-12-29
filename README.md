# CIntent-to-Proof Skills

面向产品需求、跨端技术设计、执行规划和交叉验收的四阶段 Agent Skills 工作流。目标是保证设计与实施一致、关键决策由用户确认，并减少不必要的上下文与模型额度消耗。

## 技能

| Skill | 职责 | 启用 |
| --- | --- | --- |
| [product-requirements](skills/product-requirements/SKILL.md) | 业务需求、范围和验收条件 | 识别新需求时邀请一次，用户同意后启用 |
| [architecture-design](skills/architecture-design/SKILL.md) | L2 功能级技术方案、L3 系统级架构/ADR | 明确确认或独立调用 |
| [cross-platform-plan](skills/cross-platform-plan/SKILL.md) | Spec / Plan / Tasks 和新会话执行交接 | 明确确认或独立调用 |
| [cross-verification](skills/cross-verification/SKILL.md) | 需求、设计、实际代码与测试证据交叉验收 | 明确确认或独立调用 |

```mermaid
flowchart TD
    A["需求沟通"] --> B{"架构影响分级，用户确认"}
    B -->|"L1：沿用现有架构"| D["跨端执行计划"]
    B -->|"L2/L3：新技术或架构决策"| C["架构设计"]
    C -->|"设计批准"| D
    D -->|"计划批准，复制交接提示词"| E["独立 Codex 会话实现"]
    E -->|"回原会话，提交实现证据"| F["交叉验证验收"]
    E -.->|"重大设计偏差需确认"| C
    F -.->|"重大设计偏差需确认"| C
```

L1 仅沿用现有设计；L2 对跨模块、跨端契约等功能级问题做轻量技术设计；L3 对系统边界、核心不变量、兼容/迁移等重大问题产出系统架构方案和 ADR。关键决策逐个 Ask，用户决定是否进入下一阶段；设计会话、规划会话不实施业务代码。实现由用户在目标仓库新建 Codex 会话完成。

## 安装

要求：Git、Bash；目标为采用 Agent Skills 约定的本地 Codex 环境。以下命令在已 clone 仓库的根目录执行：

```bash
bash scripts/install.sh --check
bash scripts/install.sh
```

默认在 `~/.agents/skills/` 创建指向本仓库四个技能文件夹的符号链接，便于 `git pull` 后同步。已经链接到本仓库的技能会跳过；如目标路径存在其他文件、目录或链接，脚本拒绝覆盖并说明冲突。若已有四个技能的目录且内容与仓库完全相同，可用：

```bash
bash scripts/install.sh --adopt-identical
```

此命令会先保留原目录到 `~/.agents/skill-backups/`（不在技能扫描目录内），再替换为链接；已有不一致的文件不会被覆盖。可指定 `--dest PATH` 进行隔离安装。脚本不安装其他技能、插件或依赖，不修改 Codex 配置。不要删除仓库或移动仓库路径后仍使用旧链接。迁移或更新前保留未提交更改。

Codex 桌面输入 `@` 选择技能；CLI 使用 `$skill-name`。新会话中如尚未显示，可刷新/重启。Cloud 和其他电脑的工作区不保证同步此处个人技能，需在实际环境重新安装并确认文件可读。

Superpowers 为可选能力，**不是本仓库的依赖**。原生模式不使用它；任何 Superpowers 技能均需具体名称和用户明确授权。本仓库不包含或安装 Superpowers、Frontend Design、Hook 或外部连接器。

## 验证与维护

```bash
python3 -m pip install -r scripts/requirements.txt
python3 scripts/validate.py
bash -n scripts/install.sh
```

验证脚本检查目录与 YAML frontmatter、名称/描述、调用策略、阶段交接关键引用；CI 自动执行静态检查及隔离安装 smoke test。不使用 AI 模型，不证明模型实际行为。修改应通过真实工作流观察和复核，避免仅针对提示词匹配优化。

四个 Skill 的源码以 `skills/` 为准，提交前验证，不应直接在多个副本上分别修改。用 Git tag 记录稳定版本，`CHANGELOG.md` 记录重要变更。初始版本为 v1.0.0。

## 规范与参考

- [Agent Skills specification](https://agentskills.io/specification)
- [Codex skills](https://learn.chatgpt.com/docs/build-skills)
- [Anthropic Skills](https://github.com/anthropics/skills)
- [Superpowers](https://github.com/obra/superpowers)（工作流与维护组织参考，不捆绑其内容）
- [OpenAI Plugins](https://github.com/openai/plugins)（未来可选插件分发参考）

本仓库仅包含通用工作流技能，不包含项目源码、私有需求/计划文档、凭据或其他本地技能。
