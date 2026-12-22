# Persistence

`save.json` = `{version, savedAt, state}` in the app support directory.

Write: serialize → `save.tmp` (flushed) → current file renamed to `save.bak` → tmp renamed to `save.json`.
Read: `save.json`, else `save.bak`, else a fresh game. An unreadable file is kept as `save.corrupt` for diagnosis.
Migration: `migrations[v]` upgrades v to v+1 in sequence. Unknown fields are ignored and missing ones defaulted.
A save from a newer version is never overwritten silently: it is copied aside first.

Boundaries: after every committed change (coalesced for 400 ms), and immediately on mission end and on app pause.
Saved content ids that no longer exist are dropped on load, so removing a product cannot break a save.
