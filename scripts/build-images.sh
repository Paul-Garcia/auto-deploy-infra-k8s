#!/bin/bash

# Build all Whanos Docker images
# Usage: ./scripts/build-images.sh [options]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
PUSH_TO_REGISTRY=""
REGISTRY_URL="registry.whanos.local:5000"
LANGUAGES=("c" "java" "javascript" "python" "befunge")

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
    echo "  -r, --registry URL      Registry URL (default: registry.whanos.local:5000)"
    echo "  -p, --push             Push images to registry"
    echo "  -l, --language LANG    Build specific language only"
    echo "  -h, --help             Show this help message"
    echo ""
    echo "Languages:"
    echo "  c, java, javascript, python, befunge"
    echo ""
    echo "Examples:"
    echo "  $0                                    # Build all images locally"
    echo "  $0 -p                                # Build and push all images"
    echo "  $0 -l java                           # Build only Java images"
    echo "  $0 -p -r my-registry.com:5000        # Build and push to custom registry"
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if Docker is installed and running
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    
    # Check if Docker daemon is running
    if ! docker info &> /dev/null; then
        print_error "Docker daemon is not running. Please start Docker first."
        exit 1
    fi
    
    print_success "Prerequisites check passed"
}

# Function to build image
build_image() {
    local language=$1
    local image_type=$2
    local dockerfile=$3
    
    print_status "Building whanos-$language-$image_type image..."
    
    if [ -f "images/$language/$dockerfile" ]; then
        if docker build -t "whanos-$language-$image_type:latest" -f "images/$language/$dockerfile" "images/$language/"; then
            print_success "Built whanos-$language-$image_type:latest"
            
            # Tag with timestamp
            local timestamp=$(date +%Y%m%d-%H%M%S)
            docker tag "whanos-$language-$image_type:latest" "whanos-$language-$image_type:$timestamp"
            print_success "Tagged whanos-$language-$image_type:$timestamp"
            
            # Push to registry if requested
            if [ -n "$PUSH_TO_REGISTRY" ]; then
                print_status "Pushing whanos-$language-$image_type to registry..."
                docker tag "whanos-$language-$image_type:latest" "$REGISTRY_URL/whanos-$language-$image_type:latest"
                docker tag "whanos-$language-$image_type:latest" "$REGISTRY_URL/whanos-$language-$image_type:$timestamp"
                
                if docker push "$REGISTRY_URL/whanos-$language-$image_type:latest" && \
                   docker push "$REGISTRY_URL/whanos-$language-$image_type:$timestamp"; then
                    print_success "Pushed whanos-$language-$image_type to registry"
                else
                    print_error "Failed to push whanos-$language-$image_type to registry"
                    return 1
                fi
            fi
        else
            print_error "Failed to build whanos-$language-$image_type"
            return 1
        fi
    else
        print_error "Dockerfile not found: images/$language/$dockerfile"
        return 1
    fi
}

# Function to build all images for a language
build_language_images() {
    local language=$1
    
    print_status "Building images for language: $language"
    
    # Build base image
    if ! build_image "$language" "base" "Dockerfile.base"; then
        print_error "Failed to build base image for $language"
        return 1
    fi
    
    # Build standalone image
    if ! build_image "$language" "standalone" "Dockerfile.standalone"; then
        print_error "Failed to build standalone image for $language"
        return 1
    fi
    
    print_success "All images built successfully for $language"
}

# Function to list built images
list_images() {
    print_status "Listing built Whanos images:"
    docker images | grep "whanos-" | sort
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -r|--registry)
            REGISTRY_URL="$2"
            shift 2
            ;;
        -p|--push)
            PUSH_TO_REGISTRY="true"
            shift
            ;;
        -l|--language)
            LANGUAGES=("$2")
            shift 2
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
    print_status "Whanos Docker Images Build Script"
    print_status "=================================="
    
    check_prerequisites
    
    # Change to project root directory
    cd "$(dirname "$0")/.."
    
    local failed_languages=()
    
    for language in "${LANGUAGES[@]}"; do
        if [ -d "images/$language" ]; then
            if ! build_language_images "$language"; then
                failed_languages+=("$language")
            fi
        else
            print_warning "Language directory not found: images/$language"
        fi
    done
    
    # Summary
    print_status "Build Summary:"
    list_images
    
    if [ ${#failed_languages[@]} -eq 0 ]; then
        print_success "All images built successfully!"
    else
        print_warning "Some images failed to build: ${failed_languages[*]}"
        exit 1
    fi
}

# Run main function
main
