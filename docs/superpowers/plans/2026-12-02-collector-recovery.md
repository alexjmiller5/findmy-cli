# Collector Recovery Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Recover bounded, recoverable Find My failures and expose truthful private collector health.

**Architecture:** Keep the single Swift file. Use deterministic recovery and health decisions shared by self-tests and the live collector. A private atomic state file persists health and recovery budget; a read-only `health` command never touches Find My or credentials.

**Tech Stack:** Swift, Foundation, existing macOS accessibility interfaces.

**Spec:** Approved bounded recovery and health reporting scope; requirements below.

## Global Constraints

- No live collection, native GUI tests, installation, Nix rebuild, or credential changes in this implementation phase.
- Keep coarse stream records, identity mapping, freshness semantics and exact notification-sheet handling unchanged.
- Repair requires opt-in, an unlocked active console, a display, and no unknown sheet.
- At most two restart attempts per outage, at least 900 seconds apart; persist reservations before restart. Reset the outage budget only after a complete fresh successful append.
- Three consecutive failed intervals mark degradation. Partial enumeration, unresolved rows, zero fresh rows, or failed/partial upload cannot be healthy.
- Store aggregate health only in standard private user state. Never log identity, location, token, sheet text, or response bodies.

## Review Focus

- A window exists but its tree is unreadable: bounded repair still runs.
- A session is locked/unavailable or a sheet blocks it: no restart.
- Recovery is followed by a new failure: retry budget can recover again after cooldown.
- A restart or upload fails: persisted health remains truthful across process restarts.
- The collector stops writing: the read-only health command reports stale status.

## Task 1: Recovery and health

**Files:** Modify `findmy.swift`, `README.md`, `AGENTS.md`.

**Interfaces:** `UICondition`, `RecoveryBudget`, `CollectorHealth`, and `recoverUI` are shared by deterministic self-tests and runtime.

- [x] Write regressions for blocked console/sheets, unreadable windows, cooldown/budget, relapse, partial upload and stale health.
- [x] Compile and run self-tests to observe the expected missing-feature failure.
- [x] Implement shared policy, private state persistence, read-only health command, and runtime integration.
- [x] Compile/run the complete self-test suite; exercise health with fictional state only.
- [x] Mutation-check policy gates and healthy classification in session scratch.
- [x] Update usage and current behavior.

Parent integration remains separate: final review, commit/push, installation and observation of the scheduled collector. The implementation worker does not activate changes.
