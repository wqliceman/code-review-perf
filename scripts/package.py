"""从同一份带版本号的离线包生成通用技能包和 WorkBuddy 包。"""
import re
import sys
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

import yaml


def build(source):
    name = "code-review-perf"
    prefix = f"skills/{name}/"
    with ZipFile(source) as archive:
        files = {p[len(prefix):]: archive.read(p) for p in archive.namelist()
                 if p.startswith(prefix) and not p.endswith("/")}

    _, header, body = files["SKILL.md"].decode("utf-8").split("---\n", 2)
    spec = yaml.safe_load(header)
    version = spec["metadata"]["version"]
    if spec["name"] != name or source.name != f"{name}-v{version}.zip":
        raise ValueError("技能名或发行包版本不一致")
    interface = yaml.safe_load(files["agents/openai.yaml"])["interface"]
    fields = {
        "name": name,
        "display_name": "代码深度评审与性能优化",
        "display_name_en": "Code Review & Performance",
        "description": spec["description"],
        "description_zh": interface["short_description"],
        "description_en": "Review code quality, performance, recovery and release readiness using source and runtime evidence.",
        "version": version,
        "author": "wqliceman",
    }
    # WorkBuddy 以 @路径 引用技能文档。保留模板链接，使用相同的相对目录。
    for link in re.findall(r"\]\(((?:assets|references)/[^)#]+)", body):
        if link not in files:
            raise ValueError(f"技能引用缺失: {link}")
    body = re.sub(r"\[([^\]]+)\]\((references/[^)]+\.md)\)", r"\1 @\2", body)
    front = yaml.safe_dump(fields, allow_unicode=True, sort_keys=False, width=4096)
    workbuddy = {p: data for p, data in files.items() if not p.startswith("agents/")}
    workbuddy["SKILL.md"] = f"---\n{front}---\n{body}".encode("utf-8")

    for suffix, contents in (("", files), ("-workbuddy", workbuddy)):
        path = source.with_name(f"{name}{suffix}.zip")
        with ZipFile(path, "w") as archive:
            for key, data in sorted(contents.items()):
                archive.writestr(ZipInfo(f"{name}/{key}"), data, ZIP_DEFLATED)
        with ZipFile(path) as archive:
            if archive.testzip():
                raise ValueError(f"压缩包校验失败: {path}")


if __name__ == "__main__":
    build(Path(sys.argv[1]))
