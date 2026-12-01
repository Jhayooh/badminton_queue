# CourtQueue documentation

This folder contains the product and engineering documentation for CourtQueue.

## Documents
- [PRD](PRD.md) — product goals, users, scope, workflows, requirements and acceptance criteria.
- [Architecture](architecture.md) — package boundaries, data flow, scheduling integration and persistence model.
- [Tech stack](tech-stack.md) — approved technologies, package responsibilities and implementation notes.
- [Plan](plan.md) — phased roadmap and milestone exit criteria.
- [Progress](progress.md) — current project status and immediate next steps.
- [Architecture decisions](decisions/) — records of decisions that should not be changed casually.

## Authority and scope
The document titled **CourtQueue: Approved Architecture & Decisions (Local-Only)** takes precedence over conflicting statements in the Master PRD. In particular, CourtQueue is single-writer and local-device-only. Do not add a backend, accounts, authentication, cloud storage, synchronization, or network-dependent features unless the product owner explicitly changes this requirement.

The engine package is named `badminton_queue`; the application remains named CourtQueue (working name).
