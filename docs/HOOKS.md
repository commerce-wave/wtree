# Hook System

wtree supports a hook system that can automatically execute commands when creating worktrees.

## Configuration File

Hooks can be defined in a `.wtreerc` file (JSON format):

**Locations:**
- Project-specific: `<repo-root>/.wtreerc` (higher priority)
- Global: `~/.wtreerc` (default)

**Format:**
```json
{
  "hooks": {
    "post-new": [
      "npm run build:types",
      "cp ../main/.env.local ./.env.local",
      "echo '✅ Setup complete for $BRANCH'"
    ]
  }
}
```

## Directory Structure

The `.wtreerc` file is located in the **parent directory of worktrees** and managed by Git:

```
my-backend/                    ← Worktree parent directory (Git working tree)
├── .wtreerc                  ← Here! Committed to Git ✅
├── .bare/                    ← Bare repository
├── .git                      ← gitdir pointer
├── main/                     ← worktree 1
│   ├── src/
│   └── package.json
├── feature-auth/             ← worktree 2
│   ├── src/
│   └── package.json
└── feature-payment/          ← worktree 3
    └── ...
```

**Important:**
- `.wtreerc` is located in the **parent directory**, not inside each worktree
- Managed by Git, so **committing it shares with the entire team**
- Global config (`~/.wtreerc`) is located in personal home directory, independent of Git

## Available Hooks

**`post-new`**: Executed immediately after worktree creation

**`post-pull`**: Executed after successful git pull (only when changes are pulled)
- Triggered by: `wtree sync <branch>` and `wtree sync-all`

## Environment Variables

Variables available in hook commands:
- `$BRANCH`: Branch name
- `$WORKTREE_PATH`: Full worktree path

## Enhanced JSON Parsing

**Recommended**: Install `jq` for robust JSON parsing:
```bash
# macOS
brew install jq

# Linux (Debian/Ubuntu)
sudo apt-get install jq

# Linux (RHEL/CentOS)
sudo yum install jq
```

**Benefits of jq:**
- Handles complex and nested JSON structures
- No line limits for configuration files
- More reliable parsing of `.wtreerc` files

**Note**: wtree works without `jq`, but falls back to basic grep-based parsing which has limitations with complex configurations

## Execution Examples

### post-new Hook Example

```bash
$ wtree new feature/payment

🚀 Creating new worktree: feature/payment
ℹ️  Creating new branch 'feature/payment'...
✅ Worktree created!

ℹ️  Running hooks: post-new

[1] npm run build:types
> build:types
> tsc --emitDeclarationOnly
✅ Done

[2] cp ../main/.env.local ./.env.local
✅ Done

[3] echo '✅ Setup complete for feature/payment'
✅ Setup complete for feature/payment
✅ Done

ℹ️  Navigate with:
  cd feature/payment
```

### post-pull Hook Example

```bash
$ wtree sync feature/payment

🚀 Syncing worktree: feature/payment

ℹ️  Running git pull...
✅ Synced successfully

ℹ️  Running hooks: post-pull

[1] npm install
added 5 packages in 2s
✅ Done

[2] npm run build:types
> build:types
> tsc --emitDeclarationOnly
✅ Done
```

```bash
$ wtree sync-all

🚀 Syncing all worktrees...

━━━ main
✅ Already up to date

━━━ feature/payment
✅ Synced

ℹ️  Running hooks: post-pull

[1] npm install
✅ Done

[2] npm run build:types
✅ Done

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
ℹ️  Synced: 2 / Skipped: 0 / Failed: 0 / Total: 2
```

## Skipping Hooks

When you don't want to execute hooks:
```bash
wtree new feature/quick-test --skip-hooks
wtree sync feature/payment --skip-hooks
wtree sync-all --skip-hooks
```

## Practical Examples

### Node.js Project
```json
{
  "hooks": {
    "post-new": [
      "npm install",
      "npm run build",
      "cp ../main/.env.local ./.env.local"
    ],
    "post-pull": [
      "npm install",
      "npm run build:types"
    ]
  }
}
```

### Python Project
```json
{
  "hooks": {
    "post-new": [
      "python -m venv venv",
      "source venv/bin/activate && pip install -r requirements.txt",
      "cp ../main/.env ./.env"
    ],
    "post-pull": [
      "source venv/bin/activate && pip install -r requirements.txt"
    ]
  }
}
```

### Go Project
```json
{
  "hooks": {
    "post-new": [
      "go mod download",
      "go build ./...",
      "cp ../main/.env ./.env"
    ],
    "post-pull": [
      "go mod download",
      "go build ./..."
    ]
  }
}
```

## Team Sharing

To share `.wtreerc` with your team, simply commit it to Git.

### Step 1: Add Configuration File (Team Lead/Maintainer)

```bash
cd my-backend  # Worktree parent directory

# Create .wtreerc file
cat > .wtreerc << 'EOF'
{
  "hooks": {
    "post-new": [
      "npm install",
      "npm run build:types",
      "cp ../main/.env.example ./.env.local"
    ]
  }
}
EOF

# Can commit from any worktree
cd main  # or cd feature-xxx

# Git commit
git add ../.wtreerc  # .wtreerc from parent directory
git commit -m "Add wtree hooks for automated setup"
git push origin main  # or create PR
```

### Step 2: Team Members Receive Automatically

```bash
# Existing team members - automatically received on pull
cd my-backend/main
git pull
# → .wtreerc added to parent directory!

# New team members - automatically included on setup
wtree setup git@github.com:team/backend.git my-backend
# → .wtreerc is cloned together!
```

### Step 3: Ready to Use

```bash
wtree new feature/my-work
# → Automatically runs npm install etc!
```

## Personal vs Team Settings Guide

**Project Settings (Team Shared):**
```bash
# Location: my-backend/.wtreerc
# Purpose: Common automation used by entire team
# Git: Committed ✅
# Examples: npm install, build, .env copy
```

**Global Settings (Personal):**
```bash
# Location: ~/.wtreerc
# Purpose: Personal preferences/environment settings
# Git: Independent (home directory)
# Examples: Personal editor settings, log output
```

**Priority:**
- If project has `.wtreerc` → Use project settings
- If not → Use global settings (`~/.wtreerc`)
- If neither → No hooks executed

## FAQ

**Q: How do I modify `.wtreerc`?**

Follow the standard Git workflow:
```bash
# 1. Create branch
wtree new config/update-hooks

# 2. Edit .wtreerc
vim ../.wtreerc

# 3. Commit & push
git add ../.wtreerc
git commit -m "Update hooks: add migration step"
git push origin config/update-hooks

# 4. Create PR or merge to main
```

**Q: How do I temporarily skip hooks?**

Use the `--skip-hooks` flag:
```bash
wtree new feature/quick-test --skip-hooks
```

**Q: How do I run different commands only in specific worktrees?**

Execute manually after creation:
```bash
wtree new feature/special --skip-hooks
cd feature/special
# Run desired commands directly
pip install -r requirements-dev.txt
```
