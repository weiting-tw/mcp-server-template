# [通用範本] MCP server 容器（HTTP / OAuth 遠端部署用；本機 stdio 不需要 Docker）
#
# 複製後改這幾處（下方標了 <<改>>）：第 15 行 COPY 的原始碼檔名、
# 第 21 行 ENTRYPOINT 的進入檔、第 22 行 CMD 的預設參數（port 等）。
FROM python:3.12-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt "cryptography>=42"

# <<改>> 換成你的原始碼檔名
COPY {{MAIN}}.py {{OAUTH_MODULE}}.py ./

# 非 root 執行；OAuth 執行期檔案（金鑰、client 註冊、log）collect 在 /data
RUN useradd -r -u 10001 app && mkdir /data && chown app /data
USER app
# 提示：這些是「路徑」不是機密，Docker 會報 SecretsUsedInArgOrEnv 警告，可忽略；
# 想消警告改成 runtime 用 -e 傳入即可。
ENV BRIDGE_KEY_FILE=/data/bridge-key \
    OAUTH_CLIENTS=/data/oauth-clients.json \
    AUTH_LOG=/data/auth.log

EXPOSE 8765
ENTRYPOINT ["python", "{{MAIN}}.py"]           # <<改>>
CMD ["--http", "--host", "0.0.0.0", "--port", "8765"]
