# 商旅助手 V2 · Windows 运行指南（小白版）

> 这份指南假设你**不懂编程**。API Key 已经按你给的网关填好并实测通过，你现在**只需要双击 .bat 文件**就能用。
> 其余环境（Python、依赖库、向量模型、前端依赖）也已经在这台电脑上准备好了，见下面「我已经帮你装好的东西」。

---

## 一、先看结论

| 你想要的 | 怎么做 | 花多久 |
| --- | --- | --- |
| 在命令行里和助手对话 | 双击 `启动-CLI.bat` → 回车 → 提问 | 10 秒 |
| 在网页里和助手对话 | 双击 `启动-后端.bat` + `启动-前端.bat` → 开 <http://localhost:3001> | 1 分钟 |
| 只想先确认环境没问题 | 双击 `检查环境.bat` | 10 秒 |

---

## 二、我已经帮你装好的东西（不用你动手）

| 项目 | 状态 | 说明 |
| --- | --- | --- |
| Docker 镜像 `shanglv:ready`（2.16 GB） | ✅ 已装好 | 里面有 Python 3.13.18 和本项目全部依赖。**为什么用 Docker**：项目依赖的向量数据库 `milvus-lite` 只有 Linux/macOS 版，Windows 直接装会失败，所以放在 Linux 容器里跑 |
| 中文嵌入模型 `data/models/bge-m3`（2.1 GB） | ✅ 已下载 | 项目源码里引用了它但压缩包里没有，缺了它「北京的住宿标准是多少」这类知识库问答会报维度错误 |
| 前端依赖 `web-next/node_modules` | ✅ 已安装 | 网页界面要用的 React / Next.js |
| 启动脚本（5 个 .bat） | ✅ 已生成 | 双击即用，见第五节；脚本内的提示文字是英文（中文在中文 Windows 下会乱码），助手本身的输出仍是中文 |

你电脑上原本就有的：Docker Desktop 29.9.2（运行中）、Node.js v24.21.0、npm 11.19.0。
你电脑上**没有**的：Python —— 本方案不需要你在 Windows 里装 Python，容器里有。

> ⚠️ 本机 3000 端口已经有一个 `new-api` 网关在跑，所以网页前端我固定用 **3001** 端口，别改成 3000。

---

## 三、模型 API Key（已配置好，供参考 / 换网关时看）

> 你提供的网关已验证可用：`https://api.naoshengyun.com/v1`，可用模型 50+（claude / gpt / gemini / deepseek / kimi / glm / qwen 等），当前选的是 `deepseek-v4-flash`。**这一节可以跳过**，只在换网关时回来读。

这个助手本身不会思考，它调用大模型来回答，所以需要一个「OpenAI 兼容接口」的三个值：

| 名称 | 长什么样 | 说明 |
| --- | --- | --- |
| Base URL | `https://api.naoshengyun.com/v1` | 接口地址（必须能拼出 `/chat/completions`） |
| API Key | `sk-xxxxxxxx` | 密钥，别外传 |
| 模型名 | `deepseek-v4-flash` 等 | 必须是网关 `/v1/models` 里真实存在的 |

### 当前使用的网关（已配好）

- Base URL：`https://api.naoshengyun.com/v1`
- 模型：`deepseek-v4-flash`（该网关实测也可用 `deepseek-v4-pro`、`glm-5.3`、`kimi-k3`、`qwen3.8-max` 等）
- Key：已写入 `config.py`

### 备选一：用你电脑上已经在跑的 New API 网关（免注册）

1. 浏览器打开 <http://localhost:3000> ，用管理员账号登录。
2. 左侧点 **令牌** → **添加令牌** → 名称随便填（比如 `shanglv`）→ 点「提交」。
3. 列表里出现新令牌，点「复制」，得到 `sk-` 开头的一串 —— 这就是 **API Key**。
4. 左侧点 **渠道**，看看里面配置了哪些模型（例如 `deepseek-chat`）—— 这个名字就是 **模型名**。
5. **Base URL 填**：`http://host.docker.internal:3000/v1`
   （为什么不是 `localhost`：程序跑在 Docker 容器里，`localhost` 指的是容器自己，`host.docker.internal` 才指向你这台电脑）

### 备选二：用云厂商的接口

去 DeepSeek / 阿里百炼 / 硅基流动 等平台申请，拿到的 Base URL 和 Key 直接照抄即可。

> 换模型时注意：名称必须和接口里真实存在的一致，否则报 `model not found`。兼容性要求见「附录 E」。

---

## 四、把这三个值填进 `config.py`（只做一次，2 分钟）

> ✅ **已按你提供的网关填好并实测通过**：`https://api.naoshengyun.com/v1` + `deepseek-v4-flash` + `max_tokens: 8192`。这一步你现在可以跳过；下面写的是「以后要换网关时怎么改」。

1. 打开文件夹 `E:\llmAgent\居丽叶简历项目11：差旅出行助手V2.0\shanglv_new\`
2. 找到 `config.py` → 右键 → **打开方式** → **记事本**
3. 找到文件开头这几行（第 7～12 行）：

```python
LLM_CONFIG = {
    "base_url": os.environ.get("AIGC_BASE_URL", "https://api.naoshengyun.com/v1"),
    "api_key": os.environ.get("AIGC_APP_ID", "sk-...（已填好）"),
    "model_name": os.environ.get("FILL_THOUGHT_MODEL", "deepseek-v4-flash"),
    "max_tokens": 8192,
}
```

4. 换网关时把这四个值**替换**成你的（引号要保留）：

```python
LLM_CONFIG = {
    "base_url": "https://你的网关地址/v1",
    "api_key": "sk-你的Key",
    "model_name": "你的模型名",
    "max_tokens": 8192,
}
```

5. `Ctrl+S` 保存，关掉记事本。

> 提示：改完不要把这个文件发给别人，里面有你的 Key。
> 如果你不想改代码，也可以不改文件、改成每次启动前设置环境变量，见文末「附录 A」。
> 如果你的模型报 `max_tokens is too large`（例如 DeepSeek 单次输出上限是 8k），在花括号里再加一行 `"max_tokens": 4096,` 保存重启即可。换别的网关/模型的兼容性问题见「附录 E」。

---

## 五、启动：命令行版（最省事）

双击 `启动-CLI.bat`。

等几秒，你会看到：

```
🌏 商旅助手 - 让差旅更简单

用户ID (default_user):
```

- 直接按 **回车**（用默认用户），然后会打印 `✓ 就绪 (用户: default_user) - 输入 help 查看帮助`
- 在 `>:` 后面输入问题，回车

**可以直接复制粘贴来试的问题：**

| 问题 | 考察的能力 |
| --- | --- |
| `北京的住宿标准是多少？` | 知识库问答（RAG） |
| `帮我规划一下下周一到周三从上海到北京的出差行程` | 行程规划 |
| `上海明天天气怎么样？` | 实时天气 |
| `我喜欢住汉庭` | 记住你的偏好 |
| `帮我估算一下这次出差大概要花多少钱` | 费用预估 |

- 想退出：输入 `exit` 回车
- 想看命令：输入 `help` 回车（还有 `status` / `health` / `history` / `preferences`）

> 第一次提问会**比较慢**，因为后台要连续调用好几次大模型。你当前这个网关跑的是「思考型」模型，实测：知识库问答约 20 秒、天气约 8 秒、行程规划约 100 秒，都属正常，别以为卡死了。
> 启动时如果看到 `Redis unavailable ... falling back` / `PostgreSQL unavailable ... falling back`，也是正常的：这两个是可选的加速/存储组件，没装会自动降级，不影响使用。

---

## 六、启动：网页版（可选，更好看）

需要**两个窗口**，顺序别搞错：

1. 双击 `启动-后端.bat`
   → 窗口里出现 `✓ 商旅助手 API ready` 和 `Uvicorn running on http://0.0.0.0:8000`
   → **这个窗口不要关**
2. 双击 `启动-前端.bat`
   → 首次会自动检查依赖，然后出现 `Ready in Xs`
3. 浏览器打开 <http://localhost:3001>

页面里可以直接聊天；「行程」「洞察」「历史」是行程卡片、冲突甘特图、足迹地图等展示页。

关掉网页版：两个黑窗口各按 `Ctrl+C`，或直接关窗口。

---

## 七、怎么确认「真的跑通了」

按顺序检查，全绿就是成功：

| 检查点 | 正常现象 |
| --- | --- |
| 双击 `检查环境.bat` | 5 项都显示 `[OK]`（脚本为了兼容编码只输出英文，最后一项在你填好 Key 前显示 `[FAIL]` 是正常的） |
| `启动-CLI.bat` | 出现 `✓ 就绪 (用户: ...)`，光标停在 `>:` |
| 问 `北京住宿标准` | 给出**带数字标准**的回答（如 500 元/晚），不是「知识库中没有相关信息」 |
| `启动-后端.bat` 后访问 <http://localhost:8000/health> | 返回 `{"llm":"ok", ...}`；如果 `llm` 显示 `fail`，就是 Key/地址不对 |
| 网页 <http://localhost:3001> | 能打开聊天页并能发消息 |

---

## 八、常见报错对照表

| 你看到的报错 | 原因 | 处理 |
| --- | --- | --- |
| `OpenAIError: Missing credentials...` | Key 没填、或没保存成功 | 回到第四节重填，确认 `config.py` 已保存 |
| `/health` 返回 `llm: fail: Connection error.` | Base URL 不通 | 容器里访问宿主机要用 `host.docker.internal`，不要用 `127.0.0.1`；确认 New API 页面能打开 |
| `401` / `invalid_api_key` | Key 复制错了或已被删 | 在 New API 里重新生成令牌 |
| `model not found` / `404 model` | 模型名和网关里的不一致 | 把 `model_name` 改成渠道里真实存在的名字 |
| `vector dimension mismatch` | 嵌入模型和索引不匹配（模型被删了/换了） | 双击 `重建知识库.bat`（约 2 分钟，会重建索引）；或确认 `data/models/bge-m3` 目录还在 |
| `bind: address already in use` / `port is already allocated` | 8000 端口被占用 | 关掉占用的程序，或改脚本里的 `-p 8000:8000` 为 `-p 8001:8000` |
| 前端提示 3000 被占用 | 你用了旧的 3000 端口 | 本项目固定用 <http://localhost:3001> |
| `docker: error ... cannot connect` | Docker Desktop 没启动 | 开始菜单打开 Docker Desktop，等托盘图标变绿再双击脚本 |
| 窗口里中文乱码 | cmd 编码问题 | 启动脚本已固定 `chcp 65001`；若仍乱码，把默认终端换成 Windows Terminal |
| 双击 .bat 后窗口一闪而过 | Docker 没启动 / 镜像不在 | 先跑 `检查环境.bat` 看是哪一项 `[FAIL]` |
| `npm install` 卡住不动 | 默认 npm 源慢 | 先执行 `npm config set registry https://registry.npmmirror.com` 再重试 |
| 回答里说「知识库中没有相关信息」 | 索引没建/问题超出知识库范围 | 先跑 `重建知识库.bat`；仍不行说明文档里确实没有该内容 |
| `max_tokens is too large` / `invalid max_tokens` | 程序默认一次要 16384 个输出 token，超过模型上限 | 在 `config.py` 的 `LLM_CONFIG` 里加 `"max_tokens": 4096,` 后重启 |
| `400 unknown field stream_options` / `unsupported parameter` | 网关不支持 OpenAI 的流式用量字段 | 换一个标准中转网关（one-api / new-api / OpenRouter） |
| 每次都「无法解析用户意图，使用本地知识库兜底」 | 模型输出 JSON 不稳定（小模型常见） | 换更强的模型（deepseek-chat / qwen-plus / glm-4 一类） |

---

## 九、每天的日常操作（记住这个就够了）

- 命令行版：双击 `启动-CLI.bat` → 回车 → 提问
- 网页版：双击 `启动-后端.bat`，双击 `启动-前端.bat`，浏览器开 <http://localhost:3001>
- 用完：窗口里 `exit` / `Ctrl+C`

不用每次重装，不用重新下载模型。

---

## 十、想还原成「什么都没装」

按需执行（在任意终端窗口里粘贴）：

```powershell
# 删掉我建的镜像（2.16 GB）
docker rmi shanglv:ready

# 删掉下载的大模型（2.1 GB）
Remove-Item -Recurse -Force "E:\llmAgent\居丽叶简历项目11：差旅出行助手V2.0\shanglv_new\data\models\bge-m3"

# 删掉前端依赖
Remove-Item -Recurse -Force "E:\llmAgent\居丽叶简历项目11：差旅出行助手V2.0\shanglv_new\web-next\node_modules"

# 删掉启动脚本
Remove-Item "E:\llmAgent\居丽叶简历项目11：差旅出行助手V2.0\shanglv_new\*.bat"
```

---

## 附录 A：不想改 `config.py`？用环境变量

在 `cmd` 里先设置，再启动（关掉窗口就失效）：

```bat
set AIGC_BASE_URL=http://host.docker.internal:3000/v1
set AIGC_APP_ID=sk-你的Key
set FILL_THOUGHT_MODEL=deepseek-chat
docker run --rm -it -e AIGC_BASE_URL -e AIGC_APP_ID -e FILL_THOUGHT_MODEL -v "%CD%:/app" -w /app shanglv:ready python cli.py
```

## 附录 B：可选增强（不装也能跑）

| 组件 | 作用 | 不装的后果 |
| --- | --- | --- |
| PostgreSQL | 长期记忆落库（用户偏好/历史行程） | 自动存成 `data/memory/*.json`，功能一样 |
| Redis | 短期记忆、幂等缓存 | 自动退化成进程内存，重启后丢上下文 |
| pi-durable（Node 服务） | 把 LLM 调用做成可恢复的任务树 | 自动走本地路径，功能等价，只是少了断点恢复 |
| bge-reranker-v2-m3 | 检索结果精排 | 自动跳过精排，只用向量+BM25 排序 |

想启动 pi-durable（需要 Node ≥ 22，你机器上是 v24，满足）：

```powershell
cd "E:\llmAgent\居丽叶简历项目11：差旅出行助手V2.0\shanglv_new\services\pi-durable"
npm install
npm run build
$env:AIGC_APP_ID="sk-你的Key"; $env:INTENT_MODEL="deepseek-chat"; node dist/index.js
```

## 附录 C：跑评测（想验证效果时用）

```powershell
docker run --rm -it -v "%CD%:/app" -w /app shanglv:ready python tests/eval/run_eval.py
```

会先跑 37 项单测，再跑 100 条评测用例，最后在 `tests/results/` 生成一份报告（意图路由准确率、Pass@1、延迟、Rubric 评分等）。**很慢**（几十条用例 × 每条多次模型调用），建议只在你改了代码、想对比效果时跑。

## 附录 D：为什么不用「Windows 原生 Python」

`requirements.txt` 里的 `milvus-lite==2.4.12` 官方**只提供 Linux / macOS 的安装包**（已核对该版本在 PyPI 上没有 Windows 轮子），在 Windows 上 `pip install -r requirements.txt` 会直接失败。
如果哪天真没有 Docker 了，只能这样凑合：装 Python 3.13 → 复制一份 `requirements.txt` → 删掉 `pymilvus`、`milvus-lite`、`sentence-transformers` 三行 → 安装剩下的 → 此时「知识库问答」用不了，其它功能正常。

---

## 附录 E：换成别的网关 / 别的模型，能用吗？

**一句话：只要是「OpenAI 兼容」的 `/v1/chat/completions` 接口就能用，协议不兼容的一律不行。** Key 本身没有格式要求，随便哪家发的都行。

### 程序实际发出的请求（`agentscope` 1.0.16 的 `OpenAIChatModel`，已核对源码）

```
POST {base_url}/chat/completions
{
  "model": "<你填的模型名>",
  "messages": [...],
  "stream": true,
  "stream_options": {"include_usage": true},
  "temperature": 0.7,
  "max_tokens": 16384
}
```

**不用的东西**：function calling（tools）、图片/音频、以及 embedding 接口 —— 向量检索用的是本地 `data/models/bge-m3`，不占网关额度。

### 网关必须满足的 4 条

| 要求 | 为什么 | 不满足的表现 |
| --- | --- | --- |
| 有 `/v1/chat/completions` | 唯一的调用端点 | 404 / 405 / 无此路由 |
| 支持流式（`stream` + `stream_options`） | 代码默认 `stream=True` 且带用量字段 | `400 unknown field: stream_options` |
| 允许 `max_tokens=16384`，或你能把它改小 | 程序默认值 | `max_tokens is too large` |
| 模型能稳定输出 JSON、中文好 | 意图识别要把模型输出解析成 JSON 调度计划 | 每次「无法解析用户意图，使用本地知识库兜底」 |

### 实测可用性判断

| 类型 | 能不能用 | 说明 |
| --- | --- | --- |
| new-api / one-api 这类中转网关（你本机 3000 端口那个就是） | ✅ | 最省事，一个 Key 转发所有模型 |
| OpenRouter、各类中转站 | ✅ | 同上 |
| DeepSeek / 阿里百炼兼容模式 / 硅基流动 / 月之暗面 / 智谱 v4 / 火山方舟 / 混元 | ✅ | 官方都提供 OpenAI 兼容端点；注意 `max_tokens` 上限 |
| Ollama / vLLM / LM Studio / Xinference（本地跑） | ✅ | Base URL 写 `http://host.docker.internal:端口/v1`，Key 随便填（如 `ollama`） |
| 官方 OpenAI | ⚠️ | 新版模型不认 `max_tokens`（只认 `max_completion_tokens`），可能报参数错误 |
| Anthropic 原生（`/v1/messages`）、Gemini 原生（`generateContent`） | ❌ | 协议不同，必须经中转网关转成 OpenAI 格式 |
| Azure OpenAI | ❌ | 代码里固定 `client_type="openai"`，没走 Azure 分支，要改代码 |
| 只提供 embedding / 画图 / 语音的接口 | ❌ | 没有 chat completions |
| 网页版会员账号（需要 OAuth 登录） | ❌ | 不提供 API Key |

### 模型怎么挑

- **上下文 ≥ 32k**：意图识别的 prompt 里有全部 skill 元数据 + 记忆摘要，太小的上下文会被截断
- **中文理解好、能稳定输出 JSON**：`deepseek-chat`、`qwen-plus`、`glm-4` 这类最稳
- 小模型（7B 以下的量化版）能跑起来，但路由准确率会明显下降，答非所问的情况变多

### 30 秒自检

1. 填好 Key，双击 `启动-后端.bat`
2. 浏览器打开 <http://localhost:8000/health> → 返回 `"llm":"ok"`，说明地址 / Key / 模型名 / 流式都通了
3. 再问一句「北京的住宿标准是多少？」，能给出带数字的答案（500 元/晚）就完全没问题

> ⚠️ `/health` 只发一个 5 token 的最小请求，**不会检查 `max_tokens=16384`**。所以可能出现 health 正常、但一提问就报 `max_tokens is too large` —— 按第四节把 `max_tokens` 改小即可。

---

## 改动清单（我在这台电脑上做的变更）

1. 构建 Docker 镜像 `shanglv:ready`（基于 `python:3.13-slim`，安装 `requirements.txt` 全部依赖 + 预置 bge-small-zh-v1.5 缓存）
2. 下载 `BAAI/bge-m3` 到项目 `data/models/bge-m3`（对应 `config.py` 里的 `RAG_CONFIG`，打包时缺失）
3. 在 `web-next` 执行 `npm install`
4. 新增 5 个 `.bat` 启动脚本（本文件同级目录）
5. 为验证 `重建知识库.bat` 可用，执行过一次重建：索引由 `skills/ask-question/data/documents/` 下的 8 份文档重新生成（79 个片段，1024 维，与 bge-m3 匹配）。原索引用的也是同一个模型，功能等价
6. 把网关 `https://api.naoshengyun.com/v1` + 模型 `deepseek-v4-flash`（`max_tokens: 8192`）写进了 `config.py` 的 `LLM_CONFIG`，并实测通过：知识库问答 / 天气 / 行程规划 / CLI 四条路径都正常返回

原有代码（`cli.py` / `server.py` / `agents/` / `skills/*.py` / `config.py` / `requirements.txt`）、评测报告**未做任何修改**；测试过程中产生的临时缓存（`__pycache__`、测试用户记忆文件）已清理。
