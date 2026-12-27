<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Contributing to RS-Key SDK for Python

Use Python 3.12 or newer for development. The client supports Python 3.10 and later.
No Nix shell, physical key or system USB driver is needed for unit tests.

```sh
python -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements-dev.txt
python -m pip install --no-build-isolation -e .
ruff format --check src tests examples
ruff check src tests examples
python -m mypy src
python -m pytest -q
python -m build --no-isolation
```

Tests use temporary directories and local sockets. On Unix, allow a process to
bind its own Unix socket. Use a short temporary directory if the OS limits socket
names. Keep the tests independent of the installed emulator.

## Check a change

1. Reproduce the behavior with a small test using the local test controller.
   Exercise both success and refusal. For input, cover cancellation after a write.
2. Run the checks above. Check the wheel and source archive in `dist/`. The wheel must include `py.typed` and the pytest entry point. Run pytest from an unpacked source archive as well.
3. Install the resulting package in a clean project. Copy `examples/first_key.py` there and
   run it with each backend. Verify that only owned keys stop. Use the same
   `rsk-emu` build and [contract fixtures](contracts/README.md) across both SDKs.

The emulator defines the Control API. If it changes, preserve unknown response
fields where supported, update both clients and add a compatibility test.
Keep fixture revisions together. Never include a real user’s recordings.

## Versions and review

Change the package version in `pyproject.toml` using PEP 440. Record observable changes in
[CHANGELOG.md](CHANGELOG.md). Breaking changes include altered ownership, renamed
imports and new required status fields. Document migration steps and test old
call sites before changing these contracts. Keep refactors separate from behavior
changes. A pull request should describe the failing case, results and limitations.

## Pre-commit checks

Install [Betterleaks 2.0.3](https://github.com/betterleaks/betterleaks/releases/tag/v2.0.3)
on your PATH and enable the [hook](.githooks/pre-commit) once per clone.

```sh
git config --local core.hooksPath .githooks
git hook run pre-commit
```

The hook scans the staged snapshot for secrets, redacts findings and
checks the diff for whitespace errors. Unstaged edits stay out of the checks.

Install the development requirements above. The hook runs Ruff formatting
and lint checks and pytest. It uses `.venv` if present, or the Python
environment on your PATH.
