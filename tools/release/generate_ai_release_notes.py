#!/usr/bin/env python3
"""
Generate AI-Reviewed Release Notes

Analyzes git commit logs and file changes since a specified tag/ref, categorizing
changes into two distinct sections: Functional Changes and Technical Changes.

Uses a local Ollama LLM endpoint when available, with an automatic heuristic fallback.
"""

import argparse
import datetime
import json
import os
import re
import subprocess
import sys
import urllib.request
import urllib.error

OLLAMA_HOST = os.getenv("OLLAMA_HOST", "http://localhost:11434")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "gpt-oss:20b")

def run_git_command(args):
    try:
        res = subprocess.run(["git"] + args, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, check=True)
        return res.stdout.strip()
    except Exception:
        return ""

def get_git_commits(since_ref):
    if not since_ref:
        since_ref = run_git_command(["describe", "--tags", "--abbrev=0"])
        if not since_ref:
            since_ref = "HEAD~15"
    logs = run_git_command(["log", f"{since_ref}..HEAD", "--oneline", "--pretty=format:- %s"])
    if not logs:
        logs = run_git_command(["log", "-n", "15", "--oneline", "--pretty=format:- %s"])
    return logs, since_ref

def get_git_diff_stat(since_ref):
    if not since_ref:
        return ""
    diff_stat = run_git_command(["diff", "--stat", f"{since_ref}..HEAD"])
    lines = diff_stat.splitlines()
    if len(lines) > 40:
        lines = lines[:35] + [f"... and {len(lines) - 35} more files changed."]
    return "\n".join(lines)

def query_ollama(prompt):
    url = f"{OLLAMA_HOST}/api/generate"
    payload = {
        "model": OLLAMA_MODEL,
        "prompt": prompt,
        "stream": False
    }
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"}, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            if resp.status == 200:
                body = json.loads(resp.read().decode("utf-8"))
                response_text = body.get("response", "")
                response_text = re.sub(r"<think>.*?</think>", "", response_text, flags=re.DOTALL).strip()
                return response_text
    except Exception as e:
        sys.stderr.write(f"ℹ️  AI model query unavailable ({e}). Using rule-based commit categorization.\n")
    return None

def generate_heuristic_notes(commits):
    functional = []
    technical = []

    lines = [line.strip() for line in commits.splitlines() if line.strip()]
    for line in lines:
        clean = re.sub(r"^-\s*", "", line)
        lower = clean.lower()

        # Rule check for technical vs functional
        if any(lower.startswith(p) for p in ["refactor", "chore", "test", "ci", "tool", "tools", "script", "docs", "config", "build", "bump", "deps"]) or any(kw in lower for kw in ["cleanup", "pipeline", "gitignore", "aiexclude", "release notes", "manifest"]):
            technical.append(f"- {clean}")
        else:
            functional.append(f"- {clean}")

    func_block = "\n".join(functional) if functional else "- Miscellaneous updates and improvements."
    tech_block = "\n".join(technical) if technical else "- General internal maintenance."

    return f"## 🌟 Functional Changes\n{func_block}\n\n## 🛠️ Technical Changes\n{tech_block}"

def generate_ai_release_notes(commits, diff_stat):
    prompt = f"""You are a release engineer writing release notes for an Flutter mobile application.
Analyze the following git commit logs and file changes:

GIT COMMITS:
{commits}

FILE CHANGES:
{diff_stat}

Provide release notes formatted in Markdown with EXACTLY two main sections:
1. "## 🌟 Functional Changes"
(User-facing features, UI improvements, new audio/lessons/content, gameplay enhancements, bug fixes affecting user experience)

2. "## 🛠️ Technical Changes"
(Refactoring, CI/CD pipeline, build tools, test suite updates, code organization, infrastructure)

Guidelines:
- Categorize each change logically under one of the two headings.
- Use concise bullet points summarizing the actual changes clearly.
- Do NOT include any introductory or concluding chatter. Output ONLY the two Markdown sections.
"""

    ai_output = query_ollama(prompt)
    if ai_output and "##" in ai_output:
        return ai_output

    return generate_heuristic_notes(commits)

def main():
    parser = argparse.ArgumentParser(description="Generate AI-reviewed release notes")
    parser.add_argument("--since", help="Git tag or commit ref to compare against")
    parser.add_argument("--version", default="Draft", help="Release version name (e.g. v1.0.0 or Draft)")
    parser.add_argument("--output", default="exports/release_notes_draft.txt", help="Output file path")
    args = parser.parse_args()

    commits, since_ref = get_git_commits(args.since)
    diff_stat = get_git_diff_stat(since_ref)

    if not commits:
        notes_body = "## 🌟 Functional Changes\n- No new functional changes.\n\n## 🛠️ Technical Changes\n- No new technical changes."
    else:
        notes_body = generate_ai_release_notes(commits, diff_stat)

    version_header = f"# Release {args.version}" if args.version.lower() != "draft" else "# Release Draft"
    today_str = datetime.date.today().strftime("%Y-%m-%d")

    full_document = f"""--- DRAFT RELEASE NOTES ---
{version_header}
Date: {today_str}

{notes_body}
---------------------------"""

    os.makedirs(os.path.dirname(os.path.abspath(args.output)), exist_ok=True)
    with open(args.output, "w", encoding="utf-8") as f:
        f.write(full_document + "\n")

    print(f"📄 AI-reviewed release notes written to: {args.output}")

if __name__ == "__main__":
    main()
