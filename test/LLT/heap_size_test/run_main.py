#!/usr/bin/env python3
"""Cross-platform runner for LLT cases that need the cjHeapSize environment.

This script replaces the platform-specific EXEC lines in the test files:

    linux:   export cjHeapSize=<size>; ./main
    windows: set cjHeapSize=<size> && main.exe

Usage (from the test EXEC directive, run inside the framework run directory):

    python run_main.py <cjHeapSize> [extra args passed to the test binary]

Examples:

    python run_main.py 2gb
    python run_main.py 8GB
"""

import os
import subprocess
import sys


def main() -> int:
    if len(sys.argv) < 2:
        print("usage: python run_main.py <cjHeapSize> [args...]", file=sys.stderr)
        return 2

    heap_size = sys.argv[1]
    pass_through = sys.argv[2:]

    os.environ["cjHeapSize"] = heap_size

    # linux: ./main, windows: ./main.exe (both resolve relative to the run dir)
    binary = "./main.exe" if os.name == "nt" else "./main"
    cmd = [binary] + pass_through

    print("[run_main] cjHeapSize={} cmd={}".format(heap_size, " ".join(cmd)))
    sys.stdout.flush()

    # inherit stdout/stderr so the test framework can parse the unittest summary
    return subprocess.run(cmd).returncode


if __name__ == "__main__":
    sys.exit(main())
