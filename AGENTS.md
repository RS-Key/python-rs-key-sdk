<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Working on RS-Key SDK for Python

The distribution is `rs-key-sdk`. The import name is `rs_key`. Keep the core usable with the standard library. Pytest is optional.

## Find the owner of the change

- `src/rs_key/emulator.py` starts or attaches to a process. `library.py` owns saved devices and snapshots.
- `device.py` decodes replies and controls the session. `pipe.py` implements Windows transport. `waits.py` and `schedule.py` handle timing.
- Keep `async_api.py` consistent with the synchronous surface. Exercise both in `tests/test_emulator_sdk.py`.
- Check fixture setup and failure reporting in `integrations/pytest.py` and `tests/test_pytest_attempts.py`.

## Before editing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and the closest test. Trace the public call
to its implementation and its callers. Reproduce a defect with the smallest failing
test. Check the actual assertion. A missing dependency or a timeout in setup does
not demonstrate the reported behavior.

Keep the diff focused. Use the existing types for state and errors. Keep presentation
strings out of control flow. Every new dependency needs a reason, a license check
and a review of its install or build hooks. Preserve attribution and SPDX headers.

## Contracts to protect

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
