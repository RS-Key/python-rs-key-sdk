<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Claude Code and RS-Key SDK for Python

@AGENTS.md

[AGENTS.md](AGENTS.md) defines the project rules and checks. Read it directly if
file imports are unavailable. Use [CONTRIBUTING.md](CONTRIBUTING.md) for setup.

When tracing a timeout, follow the deadline through device, waits and pipe. Cover the original exception and teardown separately. Check import behavior without pytest.

Run the documented checks from the repository root. Read each exit status before
summarizing results. Keep temporary installations and test data outside the source
tree. If a command needs physical hardware, stop after the isolated test and state
what is still unverified.
