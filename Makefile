.PHONY: init pull status build test lint propagate dev deploy test-e2e db-push db-seed

# APP variable defaults to 'all' to run targets workspace-wide.
# To target specific apps, pass APP=paws-and-effect or APP=paws-and-effect,shopify-cart-transform-bundle-app
APP ?= all

ifeq ($(APP),all)
  NX_FLAGS =
else
  NX_FLAGS = --projects=$(APP)
endif

init:
	@echo "🔄 Initializing workspace..."
	@node scripts/clone-repos.js
	@pnpm install --no-frozen-lockfile

pull:
	@echo "📥 Pulling latest changes from Monorepo Shell..."
	@git pull
	@node scripts/git-pull-all.js

status:
	@echo "🔍 Checking status across Monorepo..."
	@echo "\n========================================="
	@echo "Monorepo Shell Status:"
	@echo "========================================="
	@git status -s
	@node scripts/git-status-all.js

build:
	@echo "🛠️ Running build for project(s): $(APP)..."
	@env -u DATABASE_URL npx nx run-many -t build $(NX_FLAGS)

test:
	@echo "🧪 Running unit tests for project(s): $(APP)..."
	@env -u DATABASE_URL npx nx run-many -t test $(NX_FLAGS)

lint:
	@echo "🧹 Running linter for project(s): $(APP)..."
	@env -u DATABASE_URL npx nx run-many -t lint $(NX_FLAGS)

dev:
	@echo "💻 Starting development server for project(s): $(APP)..."
	@env -u DATABASE_URL npx nx run-many -t dev $(NX_FLAGS)

deploy:
	@echo "🚀 Deploying configuration for project(s): $(APP)..."
	@env -u DATABASE_URL npx nx run-many -t deploy $(NX_FLAGS)

test-e2e:
	@echo "🎭 Running Playwright E2E tests for project(s): $(APP)..."
	@env -u DATABASE_URL npx nx run-many -t test:e2e $(NX_FLAGS)

db-push:
	@echo "🗄️ Pushing Prisma schemas for project(s): $(APP)..."
	@env -u DATABASE_URL npx nx run-many -t db:push $(NX_FLAGS)

db-seed:
	@echo "🌱 Seeding databases for project(s): $(APP)..."
	@env -u DATABASE_URL npx nx run-many -t db:seed $(NX_FLAGS)

propagate: build
	@echo "🚀 Shared packages built and propagated successfully."
