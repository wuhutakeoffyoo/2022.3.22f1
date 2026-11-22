#!/usr/bin/env python3
"""HTTP 大文件多段并行下载器(Akamai 等支持 Range 的服务器)。

用法:
    python parallel_download.py <URL> <总字节数> <输出文件> [段数]

示例(Unity 2022.3.22f1 官方安装包):
    python parallel_download.py "https://download.unity3d.com/download_unity/887be4894c44/Windows64EditorInstaller/UnitySetup64-2022.3.22f1.exe" 2812392448 UnitySetup64-2022.3.22f1.exe 16

特性:
- N 段 Range 并发(默认 16),单段断线自动重试续传
- 产物为 <输出>.p0 ~ .p<N-1> 分段文件,全部完成后按序合并
- 任何一段不完整会导致合并后哈希失败——重跑本脚本即可续传补齐,无需重下
- 下载完成后请务必用官方 integrity/MD5 校验(防 CDN 偷换,见 docs/01-install.md)
"""
import os
import sys
import time
import threading
import urllib.request


def fetch(url: str, start: int, end: int, part_path: str, max_retry: int = 40) -> bool:
    """下载 [start, end] 闭区间到 part_path,断点续传。"""
    need = end - start + 1
    for attempt in range(max_retry):
        got = os.path.getsize(part_path) if os.path.exists(part_path) else 0
        if got >= need:
            return True
        try:
            req = urllib.request.Request(url, headers={"Range": f"bytes={start + got}-{end}"})
            with urllib.request.urlopen(req, timeout=90) as r, open(part_path, "ab") as f:
                while True:
                    chunk = r.read(512 * 1024)
                    if not chunk:
                        break
                    f.write(chunk)
        except Exception as exc:  # noqa: BLE001 网络异常统一重试
            print(f"[段 {part_path}] 第 {attempt + 1} 次重试: {exc}", flush=True)
            time.sleep(2)
    return os.path.getsize(part_path) >= need


def main() -> int:
    if len(sys.argv) < 4:
        print(__doc__)
        return 2
    url, total, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
    parts = int(sys.argv[4]) if len(sys.argv) > 4 else 16

    seg = total // parts
    threads = []
    for i in range(parts):
        s = i * seg
        e = total - 1 if i == parts - 1 else (i + 1) * seg - 1
        t = threading.Thread(target=fetch, args=(url, s, e, f"{out}.p{i}"), daemon=True)
        t.start()
        threads.append(t)
    for t in threads:
        t.join()

    ok = all(
        os.path.getsize(f"{out}.p{i}") >= ((total - 1 if i == parts - 1 else (i + 1) * seg - 1) - i * seg + 1)
        for i in range(parts)
    )
    if not ok:
        print("存在不完整分段,请重跑续传;不要合并!", file=sys.stderr)
        return 1
    with open(out, "wb") as merged:
        for i in range(parts):
            with open(f"{out}.p{i}", "rb") as p:
                while True:
                    chunk = p.read(1024 * 1024)
                    if not chunk:
                        break
                    merged.write(chunk)
    print(f"合并完成: {out}({os.path.getsize(out)} 字节)")
    print("请立即校验哈希(官方 integrity/MD5),通过后再删除分段文件。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
