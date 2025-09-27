#!/bin/bash

# Whanos Infrastructure Deployment Script
# Usage: ./scripts/deploy.sh [options]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
INVENTORY_FILE="ansible/inventory/hosts"
PLAYBOOK_FILE="ansible/site.yml"
VERBOSE=""
DRY_RUN=""

# Function to print colored output
print_status() {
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

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -i, --inventory FILE    Inventory file (default: ansible/inventory/hosts)"
    echo "  -p, --playbook FILE     Playbook file (default: ansible/site.yml)"
    echo "  -v, --verbose          Verbose output"
    echo "  -d, --dry-run          Dry run mode"
    echo "  -h, --help             Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                                    # Deploy with default settings"
    echo "  $0 -v                                # Deploy with verbose output"
    echo "  $0 -d                                # Dry run deployment"
    echo "  $0 -i custom-inventory -p custom.yml # Use custom inventory and playbook"
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if Ansible is installed
    if ! command -v ansible-playbook &> /dev/null; then
        print_error "Ansible is not installed. Please install Ansible first."
        exit 1
    fi
    
    # Check if inventory file exists
    if [ ! -f "$INVENTORY_FILE" ]; then
        print_error "Inventory file not found: $INVENTORY_FILE"
        exit 1
    fi
    
    # Check if playbook file exists
    if [ ! -f "$PLAYBOOK_FILE" ]; then
        print_error "Playbook file not found: $PLAYBOOK_FILE"
        exit 1
    fi
    
    print_success "Prerequisites check passed"
}

# Function to test connectivity
test_connectivity() {
    print_status "Testing connectivity to target hosts..."
    
    if ansible all -i "$INVENTORY_FILE" -m ping; then
        print_success "Connectivity test passed"
    else
        print_error "Connectivity test failed. Please check your inventory file and SSH configuration."
        exit 1
    fi
}

# Function to deploy infrastructure
deploy_infrastructure() {
    print_status "Starting Whanos infrastructure deployment..."
    
    # Build ansible-playbook command
    cmd="ansible-playbook -i $INVENTORY_FILE $PLAYBOOK_FILE"
    
    if [ -n "$VERBOSE" ]; then
        cmd="$cmd -vvv"
    fi
    
    if [ -n "$DRY_RUN" ]; then
        cmd="$cmd --check"
        print_warning "Running in dry-run mode"
    fi
    
    print_status "Executing: $cmd"
    
    if eval $cmd; then
        print_success "Infrastructure deployment completed successfully!"
        
        if [ -z "$DRY_RUN" ]; then
            print_status "Deployment Summary:"
            echo "  - Jenkins: http://$(grep 'ansible_host' "$INVENTORY_FILE" | head -1 | awk '{print $2}' | cut -d= -f2):8080"
            echo "  - Kubernetes Dashboard: http://$(grep 'ansible_host' "$INVENTORY_FILE" | head -1 | awk '{print $2}' | cut -d= -f2):30000"
            echo "  - Docker Registry: http://$(grep 'ansible_host' "$INVENTORY_FILE" | head -1 | awk '{print $2}' | cut -d= -f2):5000"
            echo ""
            print_status "Next steps:"
            echo "  1. Access Jenkins and login with admin/admin"
            echo "  2. Run 'Build all base images' job"
            echo "  3. Use 'link-project' job to connect your repositories"
        fi
    else
        print_error "Infrastructure deployment failed!"
        exit 1
    fi
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -i|--inventory)
            INVENTORY_FILE="$2"
            shift 2
            ;;
        -p|--playbook)
            PLAYBOOK_FILE="$2"
            shift 2
            ;;
        -v|--verbose)
            VERBOSE="true"
            shift
            ;;
        -d|--dry-run)
            DRY_RUN="true"
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Main execution
main() {
    print_status "Whanos Infrastructure Deployment Script"
    print_status "======================================"
    
    check_prerequisites
    test_connectivity
    deploy_infrastructure
    
    print_success "Deployment script completed!"
}

# Run main function
main
