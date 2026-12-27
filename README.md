<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# RS-Key SDK for Python

Start a disposable virtual security key, wait for a request or read a recording from
your own tests. The SDK controls the local `rsk-emu` process. Install the
[RS-Key Emulator](https://docs.rskey.dev/emulator/overview.html)
separately and put it on PATH. Use a build with Control API v1 and the `start`,
`status` and `step` commands. The socket-only emulator in firmware tag v0.5.0
predates these commands.

## With Nix

The flake targets Apple silicon and Linux on x86-64 or ARM64.
Build the Python module or a wheel. To run the tests from a shell,
use `nix develop -c python -m pytest -q`.

```sh
nix build
nix build '.#rs-key-sdk^dist'
nix flake check
```

The default package is also called `rs-key-sdk`. Include it in
`python3.withPackages` to import `rs_key`. The wheel is in `result-dist/`.

## Install

Use Python 3.10 or later. In a checkout, create and activate a virtual environment,
then install the project. On Windows activate it with `.venv\Scripts\Activate.ps1`.

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install .
```

The distribution is `rs-key-sdk`. Import it as `rs_key`. For pytest, install
`python -m pip install '.[pytest]'`. The package registers the `rskey` fixture.

## Mark a step without a USB driver

Run `rsk-emu start --help` to check the launcher. This example starts a temporary
Native key, reads its status and inserts a marker. Expect a listening USB/IP
export and a positive event sequence number. The key closes at the end
of the example.

```python
from rs_key import Emulator

with Emulator(export_only=True, offline=True) as key:
    print(key.status().listening)
    print(key.step())
```

Run [the isolated example](examples/first_key.py) with
`python examples/first_key.py`. It uses a fresh library. Set the environment variable
`BACKEND=picoem` to run the same check on emulated firmware.

## Connect an application

For a browser test, install the host USB/IP client and omit the export-only option.
Choose a disposable account. When a key is already running, use
`Emulator.attach(name="alice")`. Closing that handle leaves its owner's key running.
See the [integration guide](https://docs.rskey.dev/emulator/sdk/python.html)
for the complete sign-in and refusal paths.

| Symptom | Check |
| --- | --- |
| Launcher missing | Run `rsk-emu --version` in the same shell or set the SDK's launcher path |
| Listening but no HID path | Export-only waits for an external USB client. Run `rsk-emu doctor` for local attachment |
| Request expired | Read the current status and prompt again. Confirm only a request you recognize |
| Input outcome uncertain | Inspect the application and event stream before initiating another action |

Keep recordings, snapshots and credentials private. Read the
[security policy](SECURITY.md) before sharing a reproducer.

## Development

[Contributing](CONTRIBUTING.md) · [Control fixtures](contracts/README.md) ·
[Changes](CHANGELOG.md) · [AGPL-3.0-only](LICENSE)

## Verify a release

Download the package, `SHA256SUMS` and `provenance.intoto.jsonl` from
[the same release](https://github.com/RS-Key/python-rs-key-sdk/releases).
With the GitHub CLI installed, verify the package before installing it.

```sh
gh attestation verify rs_key_sdk-0.1.0-py3-none-any.whl --repo RS-Key/python-rs-key-sdk \
  --signer-workflow RS-Key/python-rs-key-sdk/.github/workflows/release-build.yml \
  --source-ref refs/tags/v0.1.0 --deny-self-hosted-runners \
  --bundle provenance.intoto.jsonl
```

For a different version, change both the filename and tag.
