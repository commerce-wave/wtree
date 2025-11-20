# wtree

> Git Worktree-based parallel development environment manager

`wtree` is a CLI tool that leverages Git's worktree feature to easily set up and manage parallel development environments where you can work on multiple branches simultaneously.

## ✨ Key Features

- 🚀 **Quick Environment Setup**: Efficient repository management using bare clone approach
- 🌿 **Easy Branch Management**: Create new branch workspace with a single command
- 📊 **Intuitive List Display**: View all worktrees and their status in table format
- 🛡️ **Safe Removal**: Protection for uncommitted changes with confirmation prompts
- 🎣 **Hook System**: Automatically run build/setup/server commands on worktree creation
- 🔄 **Batch Synchronization**: Keep all worktrees up-to-date with a single git pull
- 🧹 **Auto Cleanup**: Automatically detect and batch remove merged branches
- 📦 **Secure Auto Update**: SHA256 checksum verification for safe updates from GitHub
- 🔒 **Security-First**: Input validation and safe command execution throughout
- 💎 **Universal**: Works with all Git projects including Node.js, Python, Go, and more

## 📦 Installation

On macOS and Linux, install with a single command:

```bash
curl -fsSL https://raw.githubusercontent.com/commerce-wave/wtree/main/install.sh | bash
```

Ready to use immediately after installation:

```bash
wtree --version
```

### Uninstallation

To remove wtree from your system:

```bash
wtree uninstall
```

This will remove:
- The wtree executable from `/usr/local/bin/wtree`
- Global configuration file (`~/.wtreerc`) if it exists

Note: Your worktree environments and project-specific `.wtreerc` files will remain intact.

## 🚀 Quick Start

### 1. Set Up New Project Environment

```bash
# Method 1: Create new directory
wtree setup git@github.com:your-team/backend.git my-backend

# Method 2: Set up in current directory
mkdir my-backend && cd my-backend
wtree setup git@github.com:your-team/backend.git
```

### 2. Start Working on New Feature Branch

```bash
cd my-backend

# Create worktree for new branch
wtree new feature/user-auth

# Navigate to working directory
cd feature/user-auth

# Now you can work independently in this directory!
```

### 3. Check Worktree List

```bash
wtree list
```

Example output:
```
🚀 Worktree List

Branch                         Status          Path
────────────────────────────── ─────────────── ──────────────────────────────────────────────────
main *                         Clean           ./main
feature/user-auth              Modified        ./feature/user-auth
feature/payment                Clean           ./feature/payment
fix/login-bug                  Modified        ./fix/login-bug

ℹ️  * = Current location
```

### 4. Remove Worktree After Completion

```bash
wtree remove feature/user-auth
```

If there are uncommitted changes, you'll be provided with options to handle them safely.

## 📖 Command Reference

| Command | Description |
|---------|-------------|
| `wtree setup <repo-url> [dir]` | Initialize bare clone worktree environment |
| `wtree new <branch> [--skip-hooks]` | Create new worktree for branch |
| `wtree list` | Display all worktrees with status |
| `wtree remove <branch>` | Safely remove a worktree |
| `wtree sync <branch> [--skip-hooks]` | Run git pull on a specific worktree |
| `wtree sync-all [--skip-hooks]` | Run git pull on all worktrees |
| `wtree clean` | Batch remove merged worktrees |
| `wtree update` | Update wtree to latest version |
| `wtree uninstall` | Uninstall wtree from the system |
| `wtree --help` | Show help message |
| `wtree --version` | Show version information |

For detailed command documentation, see individual command help: `wtree <command> --help`

## 🎣 Hook System

Create a `.wtreerc` file to automatically run commands when creating worktrees or syncing:

```json
{
  "hooks": {
    "post-new": [
      "npm install",
      "cp ../main/.env.local ./.env.local"
    ],
    "post-pull": [
      "npm install",
      "npm run build:types"
    ]
  }
}
```

**Available Hooks:**
- `post-new`: Runs after creating a new worktree
- `post-pull`: Runs after successful git pull (triggered by `sync`/`sync-all`)

Place `.wtreerc` in your repository root and commit it to share with your team.

📚 **For detailed hook documentation**, see [docs/HOOKS.md](docs/HOOKS.md)

## 💡 Usage Scenarios

### Urgent Bugfix
```bash
# Working on feature branch
cd my-project/feature/new-feature

# Critical bug found! Switch to new worktree immediately
wtree new hotfix/critical-bug
cd hotfix/critical-bug

# Fix bug, commit, and return to feature work
# Your work in progress is preserved!
```

### Code Review
```bash
# Check colleague's branch for PR review
wtree new feature/colleague-work
cd feature/colleague-work

# After review is complete
wtree remove feature/colleague-work
```

### Multiple Features in Parallel
```bash
# Work on frontend and backend simultaneously
wtree new feature/frontend-ui
wtree new feature/backend-api

# Open each in separate editor windows
code feature/frontend-ui
code feature/backend-api
```

## 🤝 Using with Claude Code

`wtree` is optimized for parallel development workflows with Claude Code:

```bash
# Run independent Claude Code sessions in each worktree
cd my-project/feature/auth
claude  # Develop authentication features

cd ../feature/payment
claude  # Develop payment features
```

Since each worktree is an independent working directory:
- ✅ Maintain separate Claude Code context
- ✅ Independent development environment per branch
- ✅ Instantly switch when urgent work arises

## 🏗️ Project Structure

Directory structure of a project set up with wtree:

```
my-project/
├── .bare/                 # Git repository (bare clone)
├── .git                   # gitdir pointer file
├── .wtreerc               # Optional: hook configuration
├── main/                  # Main branch worktree
│   ├── src/
│   └── package.json
├── feature/user-auth/     # Feature branch worktree
└── feature/payment/       # Another feature branch
```

## ❓ FAQ

**Q: Can I apply wtree to an existing project?**
A: We recommend setting up a new environment with `wtree setup` in a new directory. For existing projects, back up first and then migrate to a wtree environment.

**Q: How do I manage dependencies (node_modules, etc.) between worktrees?**
A: We recommend installing dependencies independently in each worktree. If disk space is limited, you can use symbolic links or pnpm.

**Q: Can I use this on Windows?**
A: Currently supports macOS/Linux. On Windows, please use WSL (Windows Subsystem for Linux).

**Q: Is jq required for wtree to work?**
A: No, jq is optional but recommended. wtree will work without it using fallback parsing, but jq provides more robust JSON handling for complex `.wtreerc` files.

## 📚 Documentation

- [Hook System Guide](docs/HOOKS.md) - Detailed hook configuration and examples
- [Security](docs/SECURITY.md) - Security features and best practices

## 🛠️ Development & Contributing

Bug reports, feature suggestions, and Pull Requests are welcome!

```bash
# Clone repository
git clone https://github.com/commerce-wave/wtree.git
cd wtree

# Test locally
chmod +x wtree
./wtree --help

# Install locally
sudo cp wtree /usr/local/bin/wtree
```

## 📝 License

MIT License

## 🙏 Credits

- Tool leveraging Git Worktree functionality
- Designed for Claude Code parallel development workflows

---

**Made with ❤️ and a little help from Generative Magic**

If you have any questions, please leave them in [Issues](https://github.com/commerce-wave/wtree/issues)!
