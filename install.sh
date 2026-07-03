#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

INSTALL_DIR="/usr/local"
GO_ARCH=""
GO_OS="linux"
GO_TAR=""

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

detect_arch() {
    local arch=$(uname -m)
    case $arch in
        x86_64|amd64)
            GO_ARCH="amd64"
            ;;
        aarch64|arm64)
            GO_ARCH="arm64"
            ;;
        armv7l|armhf)
            GO_ARCH="armv6l"
            ;;
        *)
            print_error "Unsupported architecture: $arch"
            exit 1
            ;;
    esac
    print_info "Detected architecture: $GO_ARCH"
}

uninstall_go() {
    local go_path=$(which go 2>/dev/null || echo "")
    
    if [[ -n "$go_path" ]]; then
        print_warning "Go found at: $go_path"
        
        local go_dir=$(dirname "$go_path")
        go_dir=$(dirname "$go_dir")
        
        print_info "Removing Go directory: $go_dir"
        rm -rf "$go_dir"
        
        print_success "Go uninstalled successfully from $go_dir"
    else
        print_info "Go is not installed"
    fi
}

show_version_menu() {
    echo ""
    echo "Available Go versions:"
    echo ""
    echo "  1) go1.26.0  (2026-02-10)  - Latest"
    echo "  2) go1.25.0  (2025-08-12)"
    echo "  3) go1.24.0  (2025-02-11)"
    echo "  4) go1.23.0  (2024-08-13)"
    echo "  5) go1.22.0  (2024-02-06)"
    echo "  6) go1.21.0  (2023-08-08)"
    echo "  7) go1.20    (2023-02-01)"
    echo "  8) go1.19    (2022-08-02)"
    echo "  9) go1.18    (2022-03-15)"
    echo " 10) go1.17    (2021-08-16)"
    echo " 11) go1.16    (2021-02-16)"
    echo " 12) go1.15    (2020-08-11)"
    echo " 13) go1.14    (2020-02-25)"
    echo " 14) go1.13    (2019-09-03)"
    echo " 15) go1.12    (2019-02-25)"
    echo " 16) go1.11    (2018-08-24)"
    echo " 17) go1.10    (2018-02-16)"
    echo " 18) go1.9     (2017-08-24)"
    echo " 19) go1.8     (2017-02-16)"
    echo " 20) go1.7     (2016-08-15)"
    echo " 21) go1.6     (2016-02-17)"
    echo " 22) go1.5     (2015-08-19)"
    echo " 23) go1.4     (2014-12-10)"
    echo " 24) go1.3     (2014-06-18)"
    echo " 25) go1.2     (2013-12-01)"
    echo " 26) go1.1     (2013-05-13)"
    echo " 27) go1       (2012-03-28)"
    echo ""
    echo "  c) Cancel"
    echo ""
}

get_version_from_menu() {
    local choice
    
    while true; do
        show_version_menu
        read -p "Select Go version [1-27 or c]: " choice
        
        case $choice in
            1) GO_VERSION="1.26.0"; break ;;
            2) GO_VERSION="1.25.0"; break ;;
            3) GO_VERSION="1.24.0"; break ;;
            4) GO_VERSION="1.23.0"; break ;;
            5) GO_VERSION="1.22.0"; break ;;
            6) GO_VERSION="1.21.0"; break ;;
            7) GO_VERSION="1.20"; break ;;
            8) GO_VERSION="1.19"; break ;;
            9) GO_VERSION="1.18"; break ;;
            10) GO_VERSION="1.17"; break ;;
            11) GO_VERSION="1.16"; break ;;
            12) GO_VERSION="1.15"; break ;;
            13) GO_VERSION="1.14"; break ;;
            14) GO_VERSION="1.13"; break ;;
            15) GO_VERSION="1.12"; break ;;
            16) GO_VERSION="1.11"; break ;;
            17) GO_VERSION="1.10"; break ;;
            18) GO_VERSION="1.9"; break ;;
            19) GO_VERSION="1.8"; break ;;
            20) GO_VERSION="1.7"; break ;;
            21) GO_VERSION="1.6"; break ;;
            22) GO_VERSION="1.5"; break ;;
            23) GO_VERSION="1.4"; break ;;
            24) GO_VERSION="1.3"; break ;;
            25) GO_VERSION="1.2"; break ;;
            26) GO_VERSION="1.1"; break ;;
            27) GO_VERSION="1"; break ;;
            c|C) 
                print_info "Installation cancelled"
                exit 0
                ;;
            *)
                print_error "Invalid choice. Please select 1-27 or c"
                sleep 1
                ;;
        esac
    done
    
    print_info "Selected Go version: $GO_VERSION"
}

download_go() {
    GO_TAR="go${GO_VERSION}.${GO_OS}-${GO_ARCH}.tar.gz"
    local download_url="https://go.dev/dl/${GO_TAR}"
    
    print_info "Downloading Go ${GO_VERSION} for ${GO_OS}/${GO_ARCH}..."
    print_info "URL: $download_url"
    
    if command -v wget &> /dev/null; then
        wget --show-progress -O "/tmp/${GO_TAR}" "$download_url"
    elif command -v curl &> /dev/null; then
        curl -L --progress-bar -o "/tmp/${GO_TAR}" "$download_url"
    else
        print_error "Neither wget nor curl found. Please install one of them."
        exit 1
    fi
    
    if [[ ! -f "/tmp/${GO_TAR}" ]]; then
        print_error "Download failed!"
        exit 1
    fi
    
    print_success "Download completed!"
}

install_go() {
    print_info "Extracting Go to ${INSTALL_DIR}..."
    tar -C "${INSTALL_DIR}" -xzf "/tmp/${GO_TAR}"
    
    rm -f "/tmp/${GO_TAR}"
    
    print_success "Go installed successfully!"
}

setup_env() {
    local profile_d="/etc/profile.d"
    local go_sh="${profile_d}/go.sh"
    
    mkdir -p "$profile_d"
    
    cat > "$go_sh" << 'EOF'
export PATH=$PATH:/usr/local/go/bin
export GOPATH=$HOME/go
export PATH=$PATH:$GOPATH/bin
EOF
    
    print_info "Created $go_sh"
    
    export PATH=$PATH:/usr/local/go/bin
    export GOPATH=$HOME/go
    export PATH=$PATH:$GOPATH/bin
    
    print_success "Environment variables configured!"
}

verify_installation() {
    print_info "Verifying installation..."
    
    if command -v go &> /dev/null; then
        local version=$(go version)
        print_success "Go installed: $version"
        
        mkdir -p /tmp/go-test
        cd /tmp/go-test
        cat > hello.go << 'EOF'
package main

import "fmt"

func main() {
    fmt.Println("Hello, Go installation successful!")
}
EOF
        
        if go run hello.go &> /dev/null; then
            print_success "Go test passed!"
        else
            print_warning "Go test failed, but installation might still work."
        fi
        
        cd - &> /dev/null
        rm -rf /tmp/go-test
        
        return 0
    else
        print_error "Go installation verification failed!"
        return 1
    fi
}

main() {
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root (sudo)"
        exit 1
    fi
    
    print_info "Starting Go installation..."
    echo ""
    
    detect_arch
    uninstall_go
    get_version_from_menu
    download_go
    install_go
    setup_env
    verify_installation
    
    echo ""
    print_success "Go installation completed!"
    echo ""
    print_info "To use Go in current terminal, run:"
    echo "  source /etc/profile.d/go.sh"
    echo ""
    print_info "Or restart your terminal session."
}

main "$@"
