<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Codex and RS-Key SDK for Python

Read [AGENTS.md](AGENTS.md) at the repository root for the project rules and test
commands. Check the working tree before changing it. Keep unrelated local edits intact.

After changing a public method, check its async counterpart and run both SDK test modules. Verify that an installed wheel still exposes the pytest entry point.

If a test fails in a restricted environment, record the failing operation and run the
smallest permitted check that isolates it. Include the failing and passing assertions
in the handoff. Do not copy environment variables or raw command traces into reports.
