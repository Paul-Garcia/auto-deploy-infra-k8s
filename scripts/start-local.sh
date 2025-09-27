#!/bin/bash

# Start Whanos infrastructure locally using Docker Compose
# Usage: ./scripts/start-local.sh

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if Docker is installed and running
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    
    # Check if Docker Compose is installed
    if ! docker compose version &> /dev/null; then
        print_error "Docker Compose is not installed. Please install Docker Compose first."
        exit 1
    fi
    
    # Check if Docker daemon is running
    if ! docker info &> /dev/null; then
        print_error "Docker daemon is not running. Please start Docker first."
        exit 1
    fi
    
    print_success "Prerequisites check passed"
}

# Function to start infrastructure
start_infrastructure() {
    print_status "Starting Whanos infrastructure locally..."
    
    # Change to project root directory
    cd "$(dirname "$0")/.."
    
    # Stop any existing containers
    print_status "Stopping existing containers..."
    docker compose down --remove-orphans
    
    # Start the infrastructure
    print_status "Starting containers..."
    if docker compose up -d; then
        print_success "Infrastructure started successfully!"
        
        # Wait for services to be ready
        print_status "Waiting for services to be ready..."
        sleep 10
        
        # Show status
        print_status "Container status:"
        docker compose ps
        
        print_status "Service URLs:"
        echo "  - Jenkins: http://localhost:8081"
        echo "  - Docker Registry: http://localhost:5001"
        echo "  - Kubernetes Master: localhost:6445"
        echo ""
        print_status "Next steps:"
        echo "  1. Wait for Jenkins to fully start (may take 2-3 minutes)"
        echo "  2. Access Jenkins at http://localhost:8081"
        echo "  3. Login with admin/admin (or check initial password)"
        echo "  4. Build the Whanos base images"
        echo "  5. Test project linking"
        echo ""
        print_warning "Note: This is a local development setup. For production, use real servers with the Ansible deployment."
        
    else
        print_error "Failed to start infrastructure"
        exit 1
    fi
}

# Function to show logs
show_logs() {
    print_status "Showing container logs..."
    docker compose logs -f
}

# Function to stop infrastructure
stop_infrastructure() {
    print_status "Stopping Whanos infrastructure..."
    docker compose down
    print_success "Infrastructure stopped"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  start     Start the infrastructure (default)"
    echo "  stop      Stop the infrastructure"
    echo "  restart   Restart the infrastructure"
    echo "  logs      Show container logs"
    echo "  status    Show container status"
    echo "  help      Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0              # Start infrastructure"
    echo "  $0 start        # Start infrastructure"
    echo "  $0 stop         # Stop infrastructure"
    echo "  $0 logs         # Show logs"
}

# Main execution
main() {
    local action=${1:-start}
    
    case $action in
        start)
            print_status "Whanos Local Infrastructure Setup"
            print_status "=================================="
            check_prerequisites
            start_infrastructure
            ;;
        stop)
            stop_infrastructure
            ;;
        restart)
            stop_infrastructure
            sleep 2
            start_infrastructure
            ;;
        logs)
            show_logs
            ;;
        status)
            docker compose ps
            ;;
        help)
            show_usage
            ;;
        *)
            print_error "Unknown action: $action"
            show_usage
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
