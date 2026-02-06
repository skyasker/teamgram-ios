# Peer ER diagrams

This directory contains Mermaid ER diagrams derived from Postbox peer-related tables.

## Index

- peer-er-core
  - Scope: core peer storage, naming/indexing, associations, timeout, presence, cached data, rating
  - Files: peer-er-core.mmd, peer-er-core.svg, peer-er-core.txt

- peer-er-notify
  - Scope: notification settings + pending/behavior indexes
  - Files: peer-er-notify.mmd, peer-er-notify.svg, peer-er-notify.txt

- peer-er-chat
  - Scope: peer chat state + interface state + thread interface state + top tagged message ids
  - Files: peer-er-chat.mmd, peer-er-chat.svg, peer-er-chat.txt

- peer-er-threads
  - Scope: per-peer thread combined state + threads summary
  - Files: peer-er-threads.mmd, peer-er-threads.svg, peer-er-threads.txt

- peer-er-oplog
  - Scope: peer operation log + merged index + metadata
  - Files: peer-er-oplog.mmd, peer-er-oplog.svg, peer-er-oplog.txt

## Notes

- These are logical ERs for ValueBox tables/keys rather than strict SQL schemas.
- In peer-er-oplog, `next_merged_index_global` represents a global keyspace in metadata (not per-peer).
