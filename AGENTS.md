<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Working on RS-Key SDK for Python

The distribution is `rs-key-sdk`. The import name is `rs_key`. Keep the core usable with the standard library. Pytest is optional.

## Find the owner of the change

- `src/rs_key/emulator.py` starts or attaches to a process. `library.py` owns saved devices and snapshots.
- `device.py` decodes replies and controls the session. `pipe.py` implements Windows transport. `waits.py` and `schedule.py` handle timing.
- Keep `async_api.py` consistent with the synchronous surface. Exercise both in `tests/test_emulator_sdk.py`.
- Check fixture setup and failure reporting in `integrations/pytest.py` and `tests/test_pytest_attempts.py`.

## Working discipline

Read [CONTRIBUTING.md](CONTRIBUTING.md) and the closest test before editing.

- **Define the observable result.** Trace the public entry point to its owner
  and callers. State assumptions that affect the outcome. Resolve ambiguity
  about compatibility, data loss or permissions before changing behavior.
- **Keep the diff surgical.** Check the working tree first. Preserve unrelated
  edits. Separate refactoring from behavior changes. For a shared contract,
  check every reader and writer, including older persisted data.
- **Prove the fix.** Start with the smallest failing case through the affected
  interface. Read the assertion and confirm it fails for the reported reason.
  Keep a regression test that fails if the fix is removed. For a new guard,
  pass a deliberately bad input through the command or CI step that calls it.
- **Report evidence.** Match the relevant CI checks. Give the commands, results
  and untested cases. Distinguish a build from a runtime test. Keep changes
  local unless the maintainer explicitly requests a commit, push or release.

## Code style

- **KISS and YAGNI.** Use the smallest change that covers the whole contract,
  including errors, cancellation and cleanup. Use existing idioms. Add a
  configuration option or abstraction only when a current caller needs it.
- **DRY.** Give each shared rule, limit and status mapping one owner. Use
  domain names and units for constants. Derive expected test values
  from the contract so the same bug cannot change both sides of a test.
- **Model state explicitly.** Use protocol fields and error codes in control
  flow. Keep display text for diagnostics. Test invalid transitions, late
  replies and cancellation.
- **Make effects visible.** Keep parsing, validation and formatting free of
  writes and network calls. Name operations that change state. Preserve the
  cause of an error and test any intentional fallback.
- **Keep modules focused.** Put a new transport or codec beside its
  peers. Explain a constraint or design decision in at most three lines
  per comment. Move longer explanations into the relevant guide.
- **Justify dependencies.** Check the license, build hooks and lockfile impact.
  Preserve attribution and follow nearby SPDX headers for new source files.

## Contracts to protect

- Keep request encoding and validation shared across sync and async calls.
  For an API change, run the same controller scenario through both surfaces
  and compare exceptions, cleanup and whether a second request was sent.
  Test importing the core without pytest.
- Keep Control API v1, session identity, attachment generation and request IDs together. Never answer a newer prompt with a previous request's approval.
- A lost reply after a write has an uncertain outcome. Preserve the error code. Do not retry input automatically.
- A borrowed handle must never stop its owner. On cancellation, release only the lease held by this call. Preserve the first failure if cleanup also fails.
- Use one deadline for each operation. Cover the idle and cancelled paths. Test malformed responses and future optional fields.
- Keep the shared fixtures in `contracts/` byte-identical across SDKs. Validate against the recorded revision before changing a schema.

## Run before handoff

From the repository root in the environment described in CONTRIBUTING.md, run

```sh
ruff format --check src tests examples
ruff check src tests examples
python -m mypy src
python -m pytest -q
python -m build --no-isolation
```

For a public change, update the README example, tests and [changelog](CHANGELOG.md)
together. Change the package version in `pyproject.toml` using PEP 440. Inspect the built package in a fresh directory.
Report the command, version, result and any checks you could not run. Distinguish a
unit test from a live emulator run and from a test on a specific OS.

Use disposable data. Keep PINs, recovery material, machine names, local paths and raw
device reports out of issues, fixtures and logs. A test failure is never permission
to retry a destructive device command. Leave publication, tagging, hardware writes
and release signing to the maintainer.
