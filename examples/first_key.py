# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 RS-Key contributors
"""Read a temporary key and mark a step without attaching a USB device."""

import os
from tempfile import TemporaryDirectory

from rs_key import Emulator

with TemporaryDirectory() as home:
    with Emulator(os.getenv("BACKEND", "native"), home=home, export_only=True, offline=True) as key:
        status = key.status()
        assert status.listening and not status.usb
        print(status.capabilities.backend, "step", key.step())
