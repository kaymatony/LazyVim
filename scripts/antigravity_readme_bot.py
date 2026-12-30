#!/usr/bin/env python3
"""Antigravity Docs-Sync Bot for kaymatony/LazyVim.

Reads the current Lua configuration files and README.md, checks whether
README.md needs updates to reflect recent config changes, and writes the
updated README.md so GitHub Actions can open a Pull Request on a new branch.

Uses only Python's standard library (zero third-party dependencies).
"""

from __future__ import annotations

import json
import os
import sys
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
README_PATH = ROOT / "README.md"
MODEL = os.environ.get("ANTIGRAVITY_MODEL", "gemini-3-flash-preview")
API_KEY = (
    os.environ.get("ANTIGRAVITY_API_KEY", "").strip()
    or os.environ.get("GEMINI_API_KEY", "").strip()
)


def collect_config_context() -> str:
    lua_files = sorted((ROOT / "lua").rglob("*.lua"))
    chunks: list[str] = []
    for path in lua_files:
        rel = path.relative_to(ROOT).as_posix()
        content = path.read_text(encoding="utf-8", errors="replace")
        chunks.append(f"### FILE: {rel}\n```lua\n{content}\n```")
    return "\n\n".join(chunks)


def call_model(readme_text: str, config_context: str) -> str:
    url = (
        f"https://generativelanguage.googleapis.com/v1beta/models/"
        f"{MODEL}:generateContent?key={API_KEY}"
    )

    prompt = (
        "You are Antigravity, a technical documentation maintainer for a Neovim (LazyVim) repository.\n"
        "Compare the Lua configuration files below against the existing README.md.\n"
        "Rules:\n"
        "1. Preserve the exact numbered handbook structure (0. Prerequisites through 9. Keymap Reference).\n"
        "2. Only update factual sections (plugins, keymaps, commands, language tools, layout) that "
        "actually changed or are missing in README.md.\n"
        "3. Never invent features, stats, or plugins not present in the Lua files.\n"
        "4. If README.md is already accurate and up to date, return the exact string: NO_CHANGES\n"
        "5. Otherwise, return ONLY the complete updated README.md markdown (no surrounding code fences).\n\n"
        f"=== CURRENT README.md ===\n{readme_text}\n\n"
        f"=== LUA CONFIG FILES ===\n{config_context}\n"
    )

    payload = {
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {
            "temperature": 0.1,
        },
    }

    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="POST",
    )

    try:
        with urllib.request.urlopen(req, timeout=90) as resp:
            body = json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        err_body = exc.read().decode("utf-8", errors="replace")
        print(f"API HTTP {exc.code}: {err_body}", file=sys.stderr)
        sys.exit(1)

    candidates = body.get("candidates") or []
    if not candidates:
        print("Model returned no candidates.", file=sys.stderr)
        sys.exit(1)

    parts = candidates[0].get("content", {}).get("parts", [])
    text = "".join(p.get("text", "") for p in parts).strip()
    return text


def main() -> None:
    if not API_KEY:
        print(
            "ANTIGRAVITY_API_KEY secret is not set. Skipping Antigravity README sync.\n"
            "Add ANTIGRAVITY_API_KEY in GitHub -> Settings -> Secrets and variables -> Actions."
        )
        return

    readme_text = README_PATH.read_text(encoding="utf-8")
    config_context = collect_config_context()
    result = call_model(readme_text, config_context)

    if not result or result == "NO_CHANGES":
        print("README.md is already in sync with Lua config. No changes needed.")
        return

    # Guard against accidental outer markdown fence
    if result.startswith("```markdown"):
        result = result[len("```markdown") :].strip()
    elif result.startswith("```md"):
        result = result[len("```md") :].strip()
    if result.endswith("```"):
        result = result[:-3].rstrip()

    if result.strip() == readme_text.strip():
        print("README.md content unchanged.")
        return

    README_PATH.write_text(result + "\n", encoding="utf-8", newline="\n")
    print("README.md updated by Antigravity bot.")


if __name__ == "__main__":
    main()
