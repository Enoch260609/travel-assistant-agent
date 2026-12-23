# 智能差旅出行助手 V2.0

[界面预览](#界面预览) · [核心功能](#核心功能) · [快速开始](#快速开始) · [制度知识库](#制度知识库) · [系统设计](#系统设计) · [评测与局限](#评测与局限)

> 下周三从北京去杭州出差三天。第一天下午要见客户，帮我安排行程，估算费用，再看看和已有安排有没有冲突。

一次出差往往要同时查制度、核预算、排日程。这个项目把这些任务放进同一段对话里。用户补充日期或调整行程时，助手可以沿用已有信息，重新计算受影响的部分。结果可以在聊天窗口查看，也可以展开为时间轴、路线图和费用对比图。

**AgentScope** 负责组织智能体，**Milvus Lite 与 BM25** 检索制度原文，**OR-Tools** 求解活动排程。通过命令行、FastAPI 或 Next.js 界面都能发起对话。

## 界面预览

**商旅助手工作台 · 最近会话、行程回答与足迹入口**　[查看原图](文档和视频/assets/frontend_images/聊天页_卡片与足迹入口.png)

[![商旅助手聊天页，左侧为最近会话、差旅足迹与长期记忆入口，右侧为七日行程回答](文档和视频/assets/frontend_images/聊天页_卡片与足迹入口.png)](文档和视频/assets/frontend_images/聊天页_卡片与足迹入口.png)

| 杭州三日行程 · 按天查看路线 | 差旅足迹 · 回看历史目的地 |
| --- | --- |
| ![杭州三日行程的地图标记和每日路线](文档和视频/assets/frontend_images/行程手册_地图路线.png) | ![历史出差城市分布、常去目的地和时间线](文档和视频/assets/frontend_images/差旅足迹_历史地图.png) |
| **路线筛选 · 只看某一天的安排** | **每日时间轴 · 逐项看时段** |
| ![选中 D1 后地图只显示当天三个地点，右侧为路线总览](文档和视频/assets/frontend_images/行程手册_筛选D1.png) | ![按日期切换的每日时间轴，列出时段、活动与交通方式](文档和视频/assets/frontend_images/行程手册_每日时间轴.png) |
| **费用预估 · 对照公司上限** | **冲突检测 · 找出重叠日期** |
| ![住宿、餐饮、城际交通和市内交通的预估区间及费用上限](文档和视频/assets/frontend_images/洞察_费用对比图.png) | ![上海新计划与深圳已有行程的重叠日期](文档和视频/assets/frontend_images/洞察_冲突甘特图.png) |
| **方案比价 · 高铁与航班对比** | **出行建议 · 天气与随身物品** |
| ![北京到杭州高铁二等座、经济舱和高铁一等座的时长、票价与优缺点对比](文档和视频/assets/frontend_images/洞察_方案比价卡.png) | ![杭州出行的行李、交通、行程和健康四项建议](文档和视频/assets/frontend_images/洞察_出行建议卡.png) |

截图取自本地演示环境，数据为模拟数据；页面样式以当前构建为准。

## 核心功能

| 场景 | 可以这样问 | 重点看什么 |
| --- | --- | --- |
| 行程规划与冲突检测 | 下周三去杭州三天，和已有的上海行程冲突吗？ | 哪些日期重叠，哪些活动需要调整 |
| 制度问答与费用预估 | 杭州住两晚，每晚 480 元，预计能报多少？ | 估算费用、报销上限和可能超支的部分 |
| 交通比价与方案对比 | 周二晚坐高铁、多住一晚，和周三早班机相比哪个划算？ | 时间、交通费和额外住宿费之间的取舍 |
| 天气查询与出行建议 | 后天要在广州跑三个客户，出门要准备什么？ | 天气对出行的影响和随身物品建议 |
| 偏好与历史行程 | 以后优先选高铁。上次去杭州是什么时候？ | 已保存的出行偏好和历史记录 |

天气与网页查询需要联网。票价和行程仅供规划参考，系统不保证实时库存，也不会代订或付款。

## 快速开始

第一次体验建议先运行命令行。准备 Linux 或 Windows 的 WSL2 环境、Python 3.13 和一个兼容 OpenAI Chat Completions 的模型服务。基础模式只需 Python 和模型服务，制度问答另需[建立索引](#制度知识库)。

### 1. 安装后端

以下命令使用 Bash。已有项目的读者可以跳过克隆，直接进入包含 `server.py` 的目录。后续 Python 命令都在这个目录运行。

```bash
git clone https://github.com/Enoch260609/travel-assistant-agent.git
cd travel-assistant-agent
python3.13 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

### 2. 配置模型

按提示输入服务商提供的 API 基础地址、模型名和密钥。基础地址按服务商要求保留 `/v1` 等前缀。`AIGC_APP_ID` 在本项目中存放 API Key，输入时不会回显。

```bash
read -rp "API Base URL: " AIGC_BASE_URL
read -rp "Model ID: " FILL_THOUGHT_MODEL
read -rsp "API Key: " AIGC_APP_ID
echo
export AIGC_BASE_URL FILL_THOUGHT_MODEL AIGC_APP_ID
export PI_DURABLE_ENABLED=0
```

这些变量仅在当前终端及其子进程中生效。新开终端时需要重新激活虚拟环境并设置变量。[后端配置](config.py)从环境变量读取密钥，直接运行 Python 时不会自动加载 `.env`。请勿将密钥写入源码或前端变量。

### 3. 选择入口

**命令行**适合先体验一轮对话。

```bash
python cli.py
```

试着先说“帮我安排一次去杭州的出差”，再补充“下周三从北京出发，去三天”。观察助手如何追问缺少的信息，再把“三天”改为“四天”，查看新安排。

**HTTP 接口**适合测试结构化结果。退出命令行后，在同一终端启动服务。

```bash
python -m uvicorn server:app --host 127.0.0.1 --port 8000
```

打开 [API 文档](http://127.0.0.1:8000/docs)，展开 `POST /chat`，点击 **Try it out**，填入下面的请求体并执行。

```json
{
  "user_id": "demo",
  "session_id": "hangzhou-01",
  "message": "下周三从北京去杭州出差三天，帮我预估住宿、餐饮和交通费用。"
}
```

用 `display_text` 查看回答，用 `agents_called` 查看调用了哪些技能。继续对话时保留相同的 `user_id` 和 `session_id`，修改 `message` 即可。

> 只检查服务是否启动时访问 [根路径](http://127.0.0.1:8000/) 或 [API 文档](http://127.0.0.1:8000/docs)。发送对话、访问 `/health` 和打开 Web 聊天页都可能产生模型调用费用。

<details>
<summary>Windows PowerShell · 使用已有 Docker 镜像运行后端</summary>

仓库不附带 `shanglv:ready` 镜像。已有该镜像时，在项目根目录创建本地 `.env`，填写下列变量。请确认 `git check-ignore -v .env` 能匹配忽略规则，避免提交密钥。

```dotenv
AIGC_BASE_URL=填写模型服务基础地址
AIGC_APP_ID=填写本地密钥
FILL_THOUGHT_MODEL=填写可用模型名
PI_DURABLE_ENABLED=0
```

在 PowerShell 中运行以下命令，将变量显式传进容器。现有的后端和 CLI 批处理脚本没有传入这个文件。

```powershell
docker run --rm --env-file .env -p 127.0.0.1:8000:8000 -v "${PWD}:/app" -w /app shanglv:ready python -m uvicorn server:app --host 0.0.0.0 --port 8000
```

</details>

<details>
<summary>Web 开发预览 · Next.js 15、React 19、TypeScript、MapLibre GL</summary>

先启动 FastAPI，再用另一个终端进入项目根目录。以下命令使用 Node.js 22 或 24 和 pnpm。

**先检查 `web-next/src/lib/api.ts` 是否存在。** [聊天组件](web-next/src/components/Chat.tsx)依赖这个文件。早期提交中的 `lib/` 忽略规则会漏掉它。若克隆后缺失，安装依赖无法恢复该源码，可先使用上述命令行或 API 入口。

```bash
cd web-next
pnpm install
pnpm run dev -H 127.0.0.1 -p 3001
```

打开 [Web 聊天页](http://127.0.0.1:3001)。[Next.js 配置](web-next/next.config.mjs)将 `/api/*` 转发到 `http://localhost:8000`。如需更改后端地址，在 `web-next/.env.local` 中设置 `BACKEND_URL=http://127.0.0.1:8000` 后重启前端。

以上用于开发预览。生产构建仍有 TypeScript 类型错误，例如历史页读取了 `Prefetch` 类型未声明的 `history` 字段。

</details>

## 制度知识库

[示例语料](skills/ask-question/data/documents/)包含 8 份文本，覆盖差旅标准、报销、预订和常见问题等。它们用于演示，接入具体企业时应换成经授权的现行制度。

**初始化会删除并重建同名集合。** 首次使用制度问答或更新语料时，先停止占用本地数据库的 API 和 CLI。在已完成模型配置的 Bash 终端里执行以下命令。

```bash
python skills/ask-question/script/init_knowledge_base.py
```

脚本优先读取 `data/models/bge-m3/`。目录不存在时会尝试联网下载 `BAAI/bge-small-zh-v1.5`。索引保存在 `skills/ask-question/data/rag_knowledge/milvus_lite.db`。更换向量模型后需要重建索引。

看到“知识库初始化完成”后，重新启动对话，用下面的问题检验检索结果。

> 常规出差结束后，报销必须在一周内提交吗？

根据[示例报销规定](skills/ask-question/data/documents/02_reimbursement_policy.txt)第一节，常规时限为 **30 个自然日**，“一周内”是建议提交时间。检查回答是否区分了这两个期限。

## 系统设计

### 多智能体如何协作

[FastAPI](server.py) 和 [CLI](cli.py) 共用意图识别、技能调度与记忆模块。以开头的杭州出差请求为例，系统按以下步骤处理。

1. **判断任务和缺失信息。** [意图识别](agents/intention_agent.py)从对话中提取行程要素并生成调度计划。[调度器](agents/skill_dispatcher.py)检查目的地、出发日期和天数，缺项时返回 `needs_input`。
2. **分批执行技能。** 同优先级任务可并行运行。下游技能通过 `consumes` 声明所需的上游结果。例如[费用预估](skills/expense-estimate/SKILL.md)可使用预算标准、制度检索和信息查询结果。修改需求时，调度器可复用上一轮的信息。
3. **安排活动并核对约束。** [行程规划](skills/plan-trip/script/agent.py)先由模型生成候选活动，再用 [OR-Tools CP-SAT](skills/plan-trip/script/solver.py)处理开放时段、通勤间隔、必去项和门票预算，最后由模型组织成行程。门票预算不含住宿和交通。求解器不可用时可回退到模型规划。
4. **保存上下文。** [短期记忆](context/short_term_memory.py)保留最近对话，优先使用 Redis（默认端口 `6380`），连接失败时使用进程内存。[长期记忆](context/long_term_memory.py)保存用户偏好和历史行程，优先使用 PostgreSQL（默认端口 `5432`），连接失败时写入本地 `data/memory/`。

[技能注册器](agents/lazy_agent_registry.py)按需加载 [12 个技能](skills/)。在 Python 本地模式下，制度问答、信息查询和行程规划使用独立脚本，其余 9 个技能由 `SKILL.md` 声明，交给[通用执行器](utils/skill_runners.py)运行。

### 制度问答如何找到依据

[检索模块](skills/ask-question/script/agent.py)用 Milvus Lite 查找语义相近的片段，同时用 Jieba 分词和 BM25 查找关键词匹配的片段。RRF 按两路排名合并结果。如果本地有 `data/models/bge-reranker-v2-m3/`，再用它精排。证据不足时最多改写查询并补检一次。

<details>
<summary>查看完整架构图与可选的持久化任务服务</summary>

![差旅助手完整架构，包含可选的任务编排服务、技能执行、记忆和知识库](文档和视频/assets/architecture.png)

[打开架构大图](文档和视频/assets/architecture.png) · [下载可编辑的 Excalidraw 源文件](文档和视频/assets/architecture.excalidraw)

快速开始使用 Python 本地调度。可选的 [pi-durable 服务](services/pi-durable/)使用 Fastify 和 SQLite 保存任务检查点，支持中断恢复。Python 通过 `PI_DURABLE_URL` 访问任务服务，任务服务通过 `PY_BASE_URL` 回调 Python。任务提交成功后若等待超时，[调用方](utils/durable_turn.py)避免在本地重复执行同一任务。

</details>

## 评测与局限

[评测集](tests/eval/cases.json)有 100 个单轮用例，覆盖 12 类意图，另有 3 组多轮场景。下表来自 **2026 年 10 月 23 日的一次本地评测**。当时未记录模型版本、运行环境和 Git 提交号，原始报告保存在已忽略的 `tests/results/`，这些数字仅供历史参考。

| 指标 | 历史结果 | 判定口径 |
| --- | ---: | --- |
| 单轮路由命中 | 72 / 100 | 实际调度覆盖全部预期技能 |
| 单轮 Pass@1 | 72 / 100 | 首次执行路由命中、通过用例内容检查且无执行异常 |
| 单轮延迟 P50 / P95 | 13.4 秒 / 60.8 秒 | 从识别意图到返回结果的耗时 |
| 多轮场景 | 3 / 3 | 变更偏好、补充缺失信息、调整出差天数 |
| 会话隔离 | 未通过 | 两个用户使用相同会话名时的短期记忆检查 |

28 个未通过的单轮用例都存在路由未命中。例如 `rag_002` 询问住宿报销上限，预期查询制度，实际只调用了预算检查。单轮用例中有 42 条设置了必含词，Pass@1 无法单独衡量回答的事实准确性。会话隔离仍需复测，演示时请使用模拟数据。

### 运行测试

从项目根目录执行下面的命令，只运行[评测脚本](tests/eval/run_eval.py)中定义的单元测试。

```bash
python -m pytest tests/eval/run_eval.py -q
```

完整评测使用 `python tests/eval/run_eval.py`，会调用真实模型和模型评审，可能产生费用。请先准备隔离的测试数据与知识库。会话隔离检查依赖 Redis，持久化任务链路检查还需要启动 FastAPI 和 pi-durable。
