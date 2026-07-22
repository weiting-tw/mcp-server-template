# MCP server 發佈範本 — 新專案 checklist

把這個資料夾的 `.github/workflows/` 與 `Dockerfile` 複製到新專案，照下面走一次即可
自動發佈到 **PyPI**、**GHCR**、（選配）**Docker Hub**。整套來自 mcp-email，
mcp-email 又移植自 m2k-calendar-tools。

## 1. 複製檔案

```
新專案/
├─ .github/workflows/publish.yml   # 直接抄，不用改
├─ .github/workflows/docker.yml    # 改 1 處佔位符
└─ Dockerfile                       # 改 3 處佔位符
```

## 2. 換掉佔位符

| 檔案 | 佔位符 | 換成 |
|---|---|---|
| `docker.yml`（全部 `{{PROJECT}}`，含註解共 3 處，全域取代即可） | `{{PROJECT}}` | 你的套件名（Docker Hub image 名，如 `my-mcp`） |
| `Dockerfile`（COPY 行） | `{{MAIN}}.py {{OAUTH_MODULE}}.py` | 你的原始碼檔名 |
| `Dockerfile`（ENTRYPOINT） | `{{MAIN}}.py` | 你的進入檔 |

> `publish.yml` 全通用，不含專案名；GHCR image 名走 `ghcr.io/${{ github.repository }}` 自動帶對，不用改。
> 沒有 Dockerfile / 不需要 image 的專案，直接不放 `docker.yml` 即可。

## 3. PyPI（一次性設定，免 token）

1. pypi.org → 你的專案（或 Account → Publishing）→ **Add a pending publisher**
   - PyPI Project Name：`<套件名>`
   - Owner：`<你的 GitHub 帳號>`
   - Repository name：`<repo 名>`
   - Workflow name：`publish.yml`
   - Environment name：`pypi`
2. GitHub → repo Settings → **Environments** → 建一個叫 `pypi` 的環境
3. 確認 `pyproject.toml` 的 `name` / `version` 正確

## 4.（選配）Docker Hub

只發 GHCR 的話跳過這步（`docker.yml` 會自動略過 Docker Hub）。要發 Docker Hub：

1. Docker Hub → Account → Security → **New Access Token**（Read & Write）
2. 在 repo 加兩個 secret：
   ```bash
   gh secret set DOCKERHUB_USERNAME --body "你的帳號"
   gh secret set DOCKERHUB_TOKEN --body "dckr_pat_xxx"
   ```

## 5. 發佈

```bash
# bump pyproject.toml 的 version，commit
git tag v0.1.0 && git push origin v0.1.0
```

推 tag 後：
- `publish.yml` → build + 上傳 PyPI
- `docker.yml` → build 多架構 image（amd64 + arm64）→ push GHCR（＋ Docker Hub 若已設 secret）

補發某個既有 tag 的 image：`gh workflow run docker.yml -f tag=v0.1.0`

## 6. 驗證

```bash
uvx <套件名> --help                                   # PyPI
docker buildx imagetools inspect ghcr.io/<owner>/<repo>:<版本>   # 確認含 amd64 + arm64
```

## 備註

- **GHCR 可見性**：新套件預設可能是 private；要匿名 pull 就到 GitHub 的 package 頁
  → Package settings → Change visibility → Public。
- **首次發佈不可逆**：PyPI 同一版號無法重傳；發之前確認 version 沒發過。
- **遠端模式程式骨架**（`MODE` / per-request 憑證 contextvar pass-through /
  OAuth bridge）不在這份範本裡——那要從 mcp-email 的 `mcp_email.py` +
  `mcp_email_oauth.py` 複製，換掉驗證函式（`_verify_*_login`）、token 憑證欄位、
  品牌字串即可。
