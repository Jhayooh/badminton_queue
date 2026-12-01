# ADR-0001: Local-only, single-writer application

- **Status:** Accepted
- **Date:** 2026-12-01 (documentation date; decision supplied as already approved)
- **Decision owners:** Product owner

## Context
CourtQueue must work independently of internet connectivity. The organizer manages the session from one device. Introducing cloud infrastructure or multiple writers would add operational complexity and conflict resolution that are outside the initial product scope.

## Decision
- All application data is stored locally.
- SQLite through Drift is the permanent source of truth.
- Only the organizer's device writes session data.
- No cloud backend, accounts, authentication, remote APIs, synchronization or network-dependent features are permitted unless the product owner explicitly changes the requirement.

## Consequences
**Benefits:** fully offline core workflows, no server dependency, simpler ownership and deterministic local operation.

**Trade-offs:** uninstall/device loss can destroy private local data; local backups and user-directed export are essential. There is no multi-device collaboration or remote recovery.

## Alternatives rejected
- Supabase/Firebase or another hosted backend.
- Cloud synchronization with offline cache.
- Multi-user concurrent editing.
