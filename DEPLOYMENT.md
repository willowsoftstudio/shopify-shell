# Monorepo Shell — Multi-Repo Orchestration & Deployment Guide

Welcome to the **Monorepo Shell** (Meta-Repo) development workshop. This shell repository manages your unified `pnpm` workspace, `nx` task orchestration, shared standard packages (`packages/*`), and orchestrates independent, git-ignored sub-repositories inside `apps/` pulled from separate GitHub accounts.

---

## 1. Quick Start (Setting Up a New Machine)

To clone, bootstrap, and initialize the entire app and tooling ecosystem on a new developer machine:

1.  **Clone the Monorepo Shell:**
    ```bash
    git clone git@github.com:your-shell-account/monorepo-shell.git
    cd monorepo-shell
    ```
2.  **Bootstrap the Workspace:**
    Run the custom Makefile target which automatically reads `repos.json`, clones all missing gitignored sub-repositories into `apps/`, and runs `pnpm install`:
    ```bash
    make init
    ```
3.  **Run All Tests (Nx):**
    Verify the entire multi-repo workspace is healthy and green:
    ```bash
    make test
    ```

---

## 2. Developer Lifecycle & Workflows

### 2.1 Committing to GitHub (Independent Repositories)

Because each sub-project inside `apps/` is a separate Git repository, you can commit and push to different GitHub accounts independently.

*   **Committing to an App (e.g., `the-last-bundler`):**
    ```bash
    cd apps/the-last-bundler
    git status
    git add .
    git commit -m "feat: my app update"
    git push origin main # Pushes directly to your independent App repo!
    ```
*   **Committing to the Shell (Configs, Scripts, Shared Packages):**
    ```bash
    cd / # Return to monorepo root
    git status
    git add .
    git commit -m "chore: update workspace ts-config"
    git push origin main # Pushes directly to your central Shell repo!
    ```

### 2.2 Syncing & Status Sweep Commands
*   **Check Status across all repos:**
    Sweeps the Shell and all cloned apps inside `apps/` to identify uncommitted work:
    ```bash
    make status
    ```
*   **Pull Latest Commits across all repos:**
    Pulls updates across the entire ecosystem concurrently:
    ```bash
    make pull
    ```

---

## 3. Deployment Targets Matrix

### 3.1 Shopify CLI Extension Deployments
The Shopify function extensions (.wasm binaries) are deployed directly from within the app directories using the Shopify CLI.
*   *Command:* `npx shopify app deploy` (executed inside `/apps/the-last-bundler`)
*   *Details:* Read `/apps/the-last-bundler/DEPLOYMENT.md` for exact steps.

### 3.2 Vercel Monorepo Hosting Deployments
Vercel hosts the Express serverless backends natively. In a pnpm monorepo:
1.  Import your individual app repository (e.g., `the-last-bundler-app`) in Vercel.
2.  Set the **Root Directory** settings to **`apps/the-last-bundler`** on the Vercel Dashboard.
3.  Ensure the "Include files outside the Root Directory" option is **Enabled** so Vercel can fetch the root workspace locks and resolve shared `@mono/*` packages!
4.  Vercel automatically triggers **Preview Deployments** on non-main branches and **Production Deployments** when merging into `main`.

---

## 4. Shared Task Orchestration (Nx Graph)
You can compile, test, or lint all workspace projects in parallel utilizing Nx's dependency cache graph:
*   `pnpm build` (Runs `nx run-many -t build`)
*   `pnpm test` (Runs `nx run-many -t test`)
*   `pnpm lint` (Runs `nx run-many -t lint`)
*   `pnpm propagate` (Compiles shared packages and ensures dependents consume the latest changes)
