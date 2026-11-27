#!/usr/bin/env python3
"""One offline identity contract for installation, discovery and analysis."""
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import sys
from urllib.parse import urlsplit

SCHEMA = "taffish.rnaseq.tximeta.v1"
SAFE = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]{0,150}\Z")
FIXED = {"FORMAT", "recipe.json", "RESOURCE_LICENSE.txt", "SHA256SUMS", "READY",
         "annotation.sqlite", "preparation.json"}


def catalog():
    return {}  # A Salmon index digest is project-specific; no implicit reference choice.


def recipe_check(rec):
    fields = {"id", "version", "filename", "url", "sha256", "size", "license",
              "attribution", "digest", "index_name", "source", "organism",
              "release", "genome", "fasta_url", "prepare_bytes"}
    if not isinstance(rec, dict) or set(rec) != fields:
        raise ValueError("recipe fields must be exactly: " + ", ".join(sorted(fields)))
    for key in fields - {"size", "prepare_bytes"}:
        if not isinstance(rec[key], str) or not rec[key].strip() or any(ord(c) < 32 for c in rec[key]):
            raise ValueError("missing/invalid recipe text: " + key)
    if not SAFE.fullmatch(rec["id"]) or not SAFE.fullmatch(rec["filename"]):
        raise ValueError("unsafe resource ID/filename")
    if rec["filename"] in FIXED or not rec["filename"].endswith((".gtf", ".gtf.gz")):
        raise ValueError("annotation filename must end in .gtf or .gtf.gz")
    for key in ("sha256", "digest"):
        if not re.fullmatch(r"[a-f0-9]{64}", rec[key]):
            raise ValueError(key + " must be a lowercase SHA256")
    for key in ("size", "prepare_bytes"):
        if type(rec[key]) is not int or rec[key] <= 0:
            raise ValueError(key + " must be a positive byte count")
    if rec["prepare_bytes"] < rec["size"]:
        raise ValueError("prepare_bytes must cover at least the source size")
    if rec["source"] not in {"GENCODE", "LocalGENCODE", "LocalEnsembl"}:
        raise ValueError("offline preparation supports GENCODE, LocalGENCODE or LocalEnsembl; "
                         "Ensembl's EnsDb builder can fetch extra unpinned chromosome data. "
                         "Explicitly choose upstream LocalEnsembl semantics for local GTF, "
                         "or manage the full Ensembl API separately in R")
    for key in ("url", "fasta_url"):
        u = urlsplit(rec[key])
        if u.scheme != "https" or not u.netloc or u.username or u.password or u.fragment or u.query:
            raise ValueError("source URLs must be HTTPS without credentials/query/fragment")
    return rec


def _open_file(name, directory=None):
    fd = os.open(name, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=directory)
    if not stat.S_ISREG(os.fstat(fd).st_mode):
        os.close(fd)
        raise ValueError("not a regular resource file: " + str(name))
    return fd


def digest(path):
    with os.fdopen(_open_file(path), "rb") as stream:
        return _hash(stream)


def _hash(stream):
    h = hashlib.sha256()
    for block in iter(lambda: stream.read(1024 * 1024), b""):
        h.update(block)
    return h.hexdigest()


def valid_data(path, rec):
    with os.fdopen(_open_file(path), "rb") as stream:
        return os.fstat(stream.fileno()).st_size == rec["size"] and _hash(stream) == rec["sha256"]


def _read(fd, name):
    with os.fdopen(_open_file(name, fd), "rb") as stream:
        data = stream.read(1024 * 1024 + 1)
    if len(data) > 1024 * 1024:
        raise ValueError("resource metadata too large")
    return data.decode("utf-8")


def verify_fd(fd, name, expected=None):
    rec = recipe_check(json.loads(_read(fd, "recipe.json")))
    if name != rec["id"] or (expected is not None and rec != expected):
        raise ValueError("resource ID/recipe differs; choose a new ID/root")
    fresh = os.open(".", os.O_RDONLY | os.O_DIRECTORY, dir_fd=fd)
    try:
        names = set(os.listdir(fresh))
    finally:
        os.close(fresh)
    if names != FIXED | {rec["filename"]}:
        raise ValueError("unexpected/missing resource files: " + name)
    if _read(fd, "FORMAT") != SCHEMA + "\n":
        raise ValueError("resource schema mismatch")
    inventory = _read(fd, "SHA256SUMS")
    if _read(fd, "READY") != hashlib.sha256(inventory.encode()).hexdigest() + "\n":
        raise ValueError("invalid READY receipt")
    wanted = (FIXED - {"SHA256SUMS", "READY"}) | {rec["filename"]}
    seen = set()
    for line in inventory.splitlines():
        m = re.fullmatch(r"([a-f0-9]{64})  ([A-Za-z0-9][A-Za-z0-9._-]{0,150})", line)
        if not m or m[2] not in wanted or m[2] in seen:
            raise ValueError("invalid resource inventory")
        with os.fdopen(_open_file(m[2], fd), "rb") as stream:
            info = os.fstat(stream.fileno())
            checksum = _hash(stream)
            if checksum != m[1]:
                raise ValueError("resource checksum mismatch: " + m[2])
            if m[2] == rec["filename"] and (checksum != rec["sha256"] or info.st_size != rec["size"]):
                raise ValueError("source identity mismatch")
            if m[2] == "annotation.sqlite":
                stream.seek(0)
                if stream.read(16) != b"SQLite format 3\x00":
                    raise ValueError("not a SQLite annotation database")
        seen.add(m[2])
    if seen != wanted:
        raise ValueError("incomplete resource inventory")
    prep = json.loads(_read(fd, "preparation.json"))
    if prep.get("schema") != SCHEMA or prep.get("source_sha256") != rec["sha256"] or prep.get("digest") != rec["digest"]:
        raise ValueError("annotation preparation identity mismatch")
    if prep.get("database_class") != "TxDb":
        raise ValueError("annotation database class mismatch")
    if _read(fd, "RESOURCE_LICENSE.txt") != rec["license"] + "\n" + rec["attribution"] + "\n" + rec["url"] + "\n":
        raise ValueError("resource license/source mismatch")
    return rec


def verify_member(member, expected=None):
    fd = os.open(member, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        return verify_fd(fd, member.name, expected)
    finally:
        os.close(fd)


def verify_root(root):
    fd = os.open(root, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        members = sorted(os.listdir(fd))
        if not members:
            raise ValueError("empty resource root")
        result = []
        for name in members:
            child = os.open(name, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=fd)
            try:
                result.append(verify_fd(child, name))
            finally:
                os.close(child)
        return result
    finally:
        os.close(fd)


if __name__ == "__main__":
    try:
        if len(sys.argv) != 2:
            raise ValueError("usage: resource_validation.py ROOT")
        verify_root(Path(sys.argv[1]).resolve(strict=True))
    except (ValueError, OSError) as exc:
        print("RNASEQ_RESOURCE_ERROR " + str(exc), file=sys.stderr)
        sys.exit(2)
