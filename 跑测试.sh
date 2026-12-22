#!/usr/bin/env bash
# qi-pkg 测试入口（委托给 qi test 测试；保留 --对拍 / --联网 扩展检查）
set -uo pipefail
cd "$(dirname "$0")"

ROOT="$(cd .. && pwd)"
QI_BIN="${QI_BIN:-$(command -v qi 2>/dev/null || echo "$ROOT/target/release/qi")}"
[ -x "$QI_BIN" ] || { echo "找不到 qi 二进制：$QI_BIN" >&2; exit 1; }

"$QI_BIN" test 测试 || exit 1

for arg in "$@"; do
    if [ "$arg" = "--对拍" ]; then
        echo "▶ 与 Rust 版打包字节对拍"
        ./测试/打包对拍.sh
        echo ""
    fi
    if [ "$arg" = "--联网" ]; then
        TMP="$(mktemp -d)"
        trap 'rm -rf "$TMP"' EXIT
        "$QI_BIN" compile 命令行/主程序.qi -o "$TMP/qipkg" >/dev/null || exit 1
        echo "▶ 真注册中心只读检查（pkg.qilang.org）"
        "$TMP/qipkg" 搜索 存储 | grep -q KV && echo "  ✓ 搜索 命中 KV" || exit 1
        P="$TMP/联网项目"
        mkdir -p "$P"
        printf '[包]\n名称 = "联网项目"\n版本 = "0.1.0"\n' > "$P/qi.toml"
        (cd "$P" && "$TMP/qipkg" 添加 Graph) && [ -f "$P/qi_packages/Graph/qi_packages/KV/qi.toml" ] \
            && echo "  ✓ 装 Graph 并带出嵌套 KV" || exit 1
    fi
done
