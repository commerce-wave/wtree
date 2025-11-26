#!/bin/bash

set -e

# wtree installation script
# Usage: curl -fsSL https://raw.githubusercontent.com/commerce-wave/wtree/main/install.sh | bash

# Color definitions
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

ICON_SUCCESS="✅"
ICON_ERROR="❌"
ICON_ROCKET="🚀"
ICON_PACKAGE="📦"

print_success() {
    echo -e "${GREEN}${ICON_SUCCESS} $1${NC}"
}

print_error() {
    echo -e "${RED}${ICON_ERROR} $1${NC}" >&2
}

print_info() {
    echo -e "${CYAN}$1${NC}"
}

print_header() {
    echo -e "${BLUE}${ICON_ROCKET} $1${NC}"
}

# Main installation logic
main() {
    print_header "Starting wtree installation..."
    echo ""

    # Create temporary file
    local temp_file
    temp_file=$(mktemp)

    # Download wtree
    print_info "${ICON_PACKAGE} Downloading latest version from GitHub..."
    if curl -fsSL "https://raw.githubusercontent.com/commerce-wave/wtree/main/wtree" -o "$temp_file"; then
        chmod +x "$temp_file"
    else
        print_error "Download failed. Please check your internet connection."
        rm -f "$temp_file"
        exit 1
    fi

    # Determine installation path
    local install_path="/usr/local/bin/wtree"

    # Check and create /usr/local/bin directory
    if [[ ! -d "/usr/local/bin" ]]; then
        print_info "Creating /usr/local/bin directory..."
        if ! sudo mkdir -p "/usr/local/bin" 2>/dev/null; then
            print_error "Failed to create directory"
            rm -f "$temp_file"
            exit 1
        fi
    fi

    # Install wtree
    print_info "Installing to: $install_path"
    if mv "$temp_file" "$install_path" 2>/dev/null; then
        print_success "Installation complete!"
    else
        # Use sudo if permission issue
        if sudo mv "$temp_file" "$install_path" 2>/dev/null; then
            print_success "Installation complete!"
        else
            print_error "Installation failed. Please check permissions."
            rm -f "$temp_file"
            exit 1
        fi
    fi

    # Check version
    echo ""
    local version
    version=$(wtree --version)
    print_success "Installed version: $version"

    # Usage guide
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}🎉 wtree installation successful!${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo "Quick start:"
    echo ""
    echo -e "  ${CYAN}# 1. Set up a new project environment${NC}"
    echo -e "  wtree setup git@github.com:your-team/repo.git my-project"
    echo ""
    echo -e "  ${CYAN}# 2. Navigate to project directory${NC}"
    echo -e "  cd my-project"
    echo ""
    echo -e "  ${CYAN}# 3. Start working on a new feature branch${NC}"
    echo -e "  wtree new feature/my-feature"
    echo ""
    echo -e "  ${CYAN}# 4. Check worktree list${NC}"
    echo -e "  wtree list"
    echo ""
    echo "Help: wtree --help"
    echo -e "Docs: ${CYAN}https://github.com/commerce-wave/wtree${NC}"
    echo ""
}

main "$@"
