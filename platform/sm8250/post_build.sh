#!/usr/bin/env bash
# Copyright (c) 2026 GoRhanHee
# SPDX-License-Identifier: GPL-3.0-or-later

# Runs after the APKs/JARs are built (scripts/make_rom.sh).

"$SRC_DIR/scripts/internal/create_boot_profile.sh" || exit 1

exit 0
