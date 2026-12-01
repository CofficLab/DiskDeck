#!/usr/bin/env python3
"""校验所有 String Catalog 的语言标签覆盖一致。

DiskDeck 使用五种语言标签：en、zh-Hans、zh-Hant、zh-HK、zh-TW。
Apple 不会在 zh-Hant 与 zh-HK / zh-TW 之间自动回退，历史上同一份繁体
文案只覆盖部分标签时，部分用户会看到英文。规范：一条文案一旦提供中文，
就必须同时提供 zh-Hans、zh-Hant、zh-HK、zh-TW。

Xcode 提取出的空条目（state 为 new、尚无任何翻译）不参与校验。
"""

import json
import pathlib
import sys

ALLOWED = {"en", "zh-Hans", "zh-Hant", "zh-HK", "zh-TW"}
CHINESE = {"zh-Hans", "zh-Hant", "zh-HK", "zh-TW"}
DEFAULT_ROOT = pathlib.Path(__file__).resolve().parent.parent
ROOT = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else DEFAULT_ROOT

IGNORED_PARTS = {".build", ".swiftpm", "build", "temp", "_PluginsArchive"}


def catalogs():
    for path in ROOT.rglob("*.xcstrings"):
        if IGNORED_PARTS & set(path.parts):
            continue
        yield path


def entries(node):
    if isinstance(node, dict):
        if isinstance(node.get("localizations"), dict):
            yield node["localizations"]
        for value in node.values():
            yield from entries(value)
    elif isinstance(node, list):
        for value in node:
            yield from entries(value)


def has_translation(localizations):
    for unit in localizations.values():
        if isinstance(unit, dict) and unit.get("stringUnit"):
            return True
    return False


def main():
    errors = []
    for path in catalogs():
        data = json.loads(path.read_text(encoding="utf-8"))
        for localizations in entries(data):
            tags = set(localizations)
            relative = path.relative_to(ROOT)
            if tags - ALLOWED:
                errors.append(f"{relative}: 未预期的语言标签 {sorted(tags - ALLOWED)}")
            present = tags & CHINESE
            if present and present != CHINESE and has_translation(localizations):
                missing = sorted(CHINESE - present)
                errors.append(f"{relative}: 缺少中文标签 {missing}")
    if errors:
        for error in errors:
            print(f"ERROR: {error}")
        print(f"{len(errors)} 处语言标签不一致")
        return 1
    print("所有 catalog 的中文标签覆盖一致")
    return 0


if __name__ == "__main__":
    sys.exit(main())
