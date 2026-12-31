#!/usr/bin/env python3
"""Check that every crates.io dependency in Cargo.lock is at least N days old.

Usage: scripts/check-release-age.py [--days 14] [--lock Cargo.lock]

Freshly published crate versions are a common vector for supply-chain
attacks, so this project only accepts releases that have been public for a
while. The dates come from the sparse index (`pubtime`), the same files cargo
itself reads. Exits with status 1 if a package is too new, was withdrawn
(yanked) or has no known date.
"""

import argparse
import concurrent.futures
import datetime as dt
import functools
import json
import pathlib
import socket
import sys
import time
import tomllib
import urllib.request

_getaddrinfo = socket.getaddrinfo


@functools.lru_cache(maxsize=None)
def _ipv4_first(*args, **kwargs):
    # A broken IPv6 route makes every request wait for its timeout first. Kept in
    # memory, so hundreds of requests need only one name lookup.
    return sorted(_getaddrinfo(*args, **kwargs), key=lambda r: r[0] != socket.AF_INET)


socket.getaddrinfo = _ipv4_first

INDEX = "https://index.crates.io/"
USER_AGENT = "mrsizeme-release-age-check"


def index_path(name: str) -> str:
    n = name.lower()
    if len(n) <= 2:
        return f"{len(n)}/{n}"
    if len(n) == 3:
        return f"3/{n[0]}/{n}"
    return f"{n[:2]}/{n[2:4]}/{n}"


def fetch(name: str) -> dict:
    """All versions of a crate: version -> (publish time or None, yanked)."""
    req = urllib.request.Request(INDEX + index_path(name), headers={"User-Agent": USER_AGENT})
    for attempt in range(4):
        try:
            with urllib.request.urlopen(req, timeout=20) as resp:
                lines = resp.read().decode("utf-8").splitlines()
            break
        except OSError:
            if attempt == 3:
                raise
            time.sleep(1 + attempt)
    rows = [json.loads(line) for line in lines if line.strip()]
    return {r["vers"]: (r.get("pubtime"), r.get("yanked", False)) for r in rows}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--days", type=int, default=14)
    parser.add_argument("--lock", default="Cargo.lock")
    args = parser.parse_args()

    lock = tomllib.loads(pathlib.Path(args.lock).read_text(encoding="utf-8"))
    pkgs = [
        (p["name"], p["version"])
        for p in lock.get("package", [])
        if p.get("source", "").startswith("registry+")
    ]
    if not pkgs:
        print("no registry packages found - wrong lock file?")
        return 1
    with concurrent.futures.ThreadPoolExecutor(8) as pool:
        names = sorted({n for n, _ in pkgs})
        info = dict(zip(names, pool.map(fetch, names)))

    limit = dt.datetime.now(dt.timezone.utc) - dt.timedelta(days=args.days)
    bad = []
    for name, version in pkgs:
        published, yanked = info[name].get(version, (None, False))
        if yanked:
            bad.append(f"WITHDRAWN: {name}@{version}")
        if published is None:
            bad.append(f"NO DATE: {name}@{version}")
        elif dt.datetime.fromisoformat(published.replace("Z", "+00:00")) > limit:
            bad.append(f"TOO NEW: {name}@{version} ({published[:10]})")
    print("\n".join(bad) if bad else f"OK: {len(pkgs)} registry packages, all older than {args.days} days")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
