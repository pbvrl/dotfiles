#!/usr/bin/env -S uv run --script

import json
import os
import sys
import difflib
import subprocess
import html


MAX_BODY_BYTES = 3500

ROUTINE_MS = 2000
CODE_MS = 10000


def truncate(body: str):
    encoded = body.encode()
    if len(encoded) <= MAX_BODY_BYTES:
        return body
    clipped = encoded[:MAX_BODY_BYTES].decode(errors="ignore")
    head, sep, _ = clipped.rpartition("\n")
    return (head if sep else clipped) + "\n[truncated]"


def notify(
    body: str,
    title: str = "",
    timeout: int = ROUTINE_MS,
):
    cmd = [
        "notify-send",
        "--app-name",
        "claude",
        "--urgency",
        "low",
        "--expire-time",
        str(timeout),
        title or "claude",
        truncate(body),
    ]
    try:
        subprocess.call(cmd, timeout=5)
    except (OSError, subprocess.TimeoutExpired):
        pass


def code_title(data: dict, path: str):
    cwd = data.get("cwd") or ""
    projects = os.path.expanduser("~/projects/")
    project = (
        cwd.removeprefix(projects)
        if cwd.startswith(projects)
        else os.path.basename(cwd)
    )
    return f"{project} · {path.removeprefix(cwd + '/')}"


def create_diff(old: str, new: str):
    diff_generator = difflib.unified_diff(
        old.splitlines(), new.splitlines(), lineterm="", n=3
    )
    diff_str = "\n".join(diff_generator)
    return diff_str


ADDED = "\U0001f7e9"  # green square
REMOVED = "\U0001f7e5"  # red square
GUTTER = " "


def generate_diff_markup(diff_str: str):
    diff_lines = diff_str.splitlines()[3:]
    markup_lines = []
    for line in diff_lines:
        prefix = line[:1]
        # fnott decodes HTML
        content = html.escape(line[1:], quote=False) if len(line) > 1 else ""
        if prefix == "+":
            markup_lines.append(f"{ADDED} {content}")
        elif prefix == "-":
            markup_lines.append(f"{REMOVED} {content}")
        else:
            markup_lines.append(f"{GUTTER} {content}")
    return "\n".join(markup_lines)


if __name__ == "__main__":
    data = json.load(sys.stdin)
    hook = data.get("hook_event_name")
    if hook == "PostToolUse":
        tool = data.get("tool_name")
        input = data.get("tool_input")
        response = data.get("tool_response")
        if tool == "Task":
            if input.get("subagent_type") == "general-purpose":
                notify(f"{tool} - {input.get('description')}")
            else:
                notify(
                    f"{tool} - {input.get('subagent_type')} - {input.get('description')}"
                )
        elif tool == "Bash":
            notify(
                input.get("command"),
                title=f"{tool} - {input.get('description')}",
            )
        elif tool == "Glob":
            notify(f"{tool} - {input.get('pattern')}")
        elif tool == "Grep":
            notify(
                f"{input.get('pattern')}",
                title=f"{tool} at {input.get('path')}",
            )
        elif tool == "Read":
            notify(f"{tool} {input.get('file_path')}")
        elif tool == "Edit":
            diff = create_diff(input.get("old_string", ""), input.get("new_string", ""))
            markup = generate_diff_markup(diff)
            notify(
                markup,
                title=code_title(data, input.get("file_path", "Unknown")),
                timeout=CODE_MS,
            )
        elif tool == "Write":
            diff = create_diff("", input.get("content"))
            markup = generate_diff_markup(diff)
            notify(
                markup,
                title="Write " + code_title(data, input.get("file_path")),
                timeout=CODE_MS,
            )
        elif tool == "TodoWrite":
            pass
            # todos = input.get("todos", [])
            # for i, td in enumerate(input.get("todos", []), 1):
            #     notify(f"Todo {td.get('status', '')} - {td.get('content', '')}")
        elif tool == "WebFetch":
            notify(f"{tool} - {input.get('url')} - {input.get('prompt')}")
        elif tool == "WebSearch":
            notify(f"{tool} - {input.get('query')}")
        elif tool == "NotebookEdit":
            diff = create_diff("", input.get("new_source"))
            markup = generate_diff_markup(diff)
            notify(
                markup,
                title=f"{tool} " + code_title(data, input.get("notebook_path")),
                timeout=CODE_MS,
            )
        elif tool == "BashOutput":
            notify(f"{tool} - {input.get('bash_id')}")
        elif tool == "KillShell":
            notify(f"{tool} - {input.get('shell_id')}")
        elif tool == "ExitPlanMode":
            if response.get("isAgent"):
                notify(f"{tool} - AGENT - {response.get('plan')}")
            else:
                notify(f"{tool} - {response.get('plan')}")
        elif tool == "SlashCommand":
            if response.get("success"):
                notify(f"{tool} - {input.get('command')} - Success")
            else:
                notify(f"{tool} - {input.get('command')} - Failure")
        else:
            notify(f"{tool} - {input}")

    sys.exit(0)
