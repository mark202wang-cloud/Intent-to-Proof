#!/usr/bin/env python3
"""Deterministic structural validation. Does not invoke an AI model."""
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1] / "skills"
POLICIES = {
    "product-requirements": True,
    "architecture-design": False,
    "cross-platform-plan": False,
    "cross-verification": False,
}
ROUTES = {
    "product-requirements": ("architecture-design", "cross-platform-plan", "L1", "L2", "L3"),
    "architecture-design": ("cross-platform-plan", "product-requirements", "DESIGN-ID", "ADR-ID"),
    "cross-platform-plan": ("architecture-design", "cross-verification", "DESIGN-ID", "ADR-ID"),
    "cross-verification": ("architecture-design", "DESIGN-ID", "ADR-ID"),
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def validate_skill(name, implicit):
    folder = ROOT / name
    md = folder / "SKILL.md"
    metadata = folder / "agents" / "openai.yaml"
    require(md.is_file() and metadata.is_file(), f"{name}: missing required files")
    text = md.read_text(encoding="utf-8")
    match = re.match(r"\A---\n(.*?)\n---\n(.*)\Z", text, re.S)
    require(match, f"{name}: invalid YAML frontmatter")
    frontmatter = yaml.safe_load(match[1])
    require(isinstance(frontmatter, dict), f"{name}: invalid metadata")
    skill_name = frontmatter.get("name")
    require(skill_name == name and len(name) <= 64 and re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", name), f"{name}: invalid skill name")
    description = frontmatter.get("description")
    require(isinstance(description, str) and 1 <= len(description.strip()) <= 1024, f"{name}: invalid description")
    require(match[2].strip(), f"{name}: empty instructions")
    config = yaml.safe_load(metadata.read_text(encoding="utf-8"))
    require(isinstance(config, dict) and isinstance(config.get("policy"), dict) and config["policy"].get("allow_implicit_invocation") is implicit, f"{name}: wrong invocation policy")
    for reference in ROUTES[name]:
        require(reference in match[2], f"{name}: missing handoff reference {reference}")
    print(f"PASS {name}")


def main():
    require({p.name for p in ROOT.iterdir() if p.is_dir()} == set(POLICIES), "Unexpected/missing skill directory")
    for name, policy in POLICIES.items():
        validate_skill(name, policy)
    print("PASS all four skills; structural checks only")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, yaml.YAMLError) as error:
        print(f"FAIL: {error}", file=sys.stderr)
        sys.exit(1)
