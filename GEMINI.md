# Gemini CLI Project Rules & Architecture Mandates — Monorepo Shell

Welcome to the **Monorepo Shell** (Meta-Repo) development workshop. This document acts as the foundational guide and team ruleset for this codebase. Any subsequent AI agent sessions, code edits, and developer modifications **must** strictly adhere to the guidelines and conventions established below.

---

## 1. Monorepo Architecture Standards

*   **Package Manager:** This project is managed strictly by `pnpm` workspaces (v11).
*   **Task Runner:** `nx` (v19) is the sole task orchestrator and caching agent for building, testing, and linting the workspace.
*   **Project Segregation:**
    *   **Shared Packages (`packages/*`):** Maintained directly inside the Shell Git repository. Any app inside `apps/` can link to them via standard pnpm workspace protocols.
    *   **Independent Apps (`apps/*`):** These are **gitignored** inside the Shell and pulled as separate, independent Git projects from different GitHub accounts using our custom synchronization tooling.
*   **Build & Test Output Isolation:** Every project **must** compile its build outputs (`dist/`) and write its test outputs (such as vitest `coverage/`, playwright `test-results/` and `playwright-report/`) strictly into its **own local directory relative to its project root**. The Monorepo Shell root directory must always remain pristine.

---

## 2. Shared Workspace Standards & Tooling

*   **TypeScript standards:**
    *   All packages and apps must extend the shared workspace TS configuration:
        `"extends": "@mono/ts-config/tsconfig.base.json"`
    *   TypeScript compilation must always be strict. Under no circumstances should type casting to `any` or disabling compiler warnings be used to bypass type checking.
*   **pnpm Whitelists (`pnpm-workspace.yaml`):**
    *   Because pnpm v11 strictly gates dependency scripts, any packages requiring post-install compile scripts (e.g., Prisma, esbuild, wasm-opt, nx) **must** be explicitly whitelisted inside `allowBuilds` inside `pnpm-workspace.yaml`.

---

## 3. Core App Logic & Gating Rules

Any additions or refactoring inside `apps/the-last-bundler/` must comply with these architectural mandates:

*   **Fulfillment SKU Decomposition (Orders Webhook):**
    *   Inside the `orders/create` webhook loop, SKU decomposition is a **Premium Gated Feature**.
    *   If the database session's `isPremium` status is `true`, simulate Shopify's Order Edit API to split the parent bundle line item into its individual component SKUs. Output structured logs prefixed with `[Fulfillment Sync] [Premium]`.
    *   If `isPremium` is `false`, log a locked notice: `[Fulfillment Sync] [Free Tier] ... but SKU Decomposition is locked`.
*   **Recursive Quantity Capping (`limitOne` / `maxOrderLimit`):**
    *   To prevent storefront checkout price-doubling when duplicate items remain in the cart, the Cart Transform WASM function (`run.ts`) must enforce customizable `maxOrderLimit` and `limitOne` checks.
    *   If a bundle has a limit enabled, the function **must check for the parent variant's presence in `cart.lines`** (from previous recursive merge runs). If the parent variant GID already exists, **the function must strictly skip and block any further merges for that deal**!
*   **Active/Draft Toggle Gating:**
    *   Bundles stored as `DRAFT` in your Postgres database must be **strictly excluded** from Shopify's `active_bundles` metafield array.
    *   When the database updates or deletes any bundle, only `ACTIVE` deals can be compiled and synced to Shopify, guaranteeing draft deals never trigger on storefront checkouts!
*   **Resilient Fallback Publishing:**
    *   When saving a bundle, if the list of sales channel `publications` is empty, the backend **must automatically query Shopify for all active sales channel publications** and publish the parent product to all of them by default, preventing `parent_variant_not_found` storefront errors.
*   **Self-Healing Sweeper:**
    *   The `GET /api/bundles` endpoint must act as an automated, database-independent self-healing engine. It must query the `active_bundles` metafield directly as the primary list, verify that every variant ID exists in Shopify, and purge any manually deleted deals instantly.

---

## 4. Multi-Repo Sync CLI Tooling

A root **`Makefile`** and Node scripts inside `scripts/` automate the workspace lifecycle:
*   **`make init`**: Reads `repos.json`, clones missing sub-repositories into `apps/`, and runs `pnpm install`.
*   **`make pull`**: Concurrently pulls updates across the Shell and all cloned apps.
*   **`make status`**: Runs a git status sweep across all projects.
*   **`make build` / `make test` / `make test-e2e`**: Runs compilation, unit tests, and Playwright E2E tests through the Nx runner.
