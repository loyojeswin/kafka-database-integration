#!/bin/bash

# Build All Services Script for Kafka Database Integration
# This script builds all database integration services and streams

echo "🏗️  Building all Kafka database integration services..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    print_error "Maven is not installed or not in PATH"
    exit 1
fi

# Check if Java is installed
if ! command -v java &> /dev/null; then
    print_error "Java is not installed or not in PATH"
    exit 1
fi

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

print_status "Project root: $PROJECT_ROOT"

# Array of services and streams to build
services=(
    "services/user-cdc-processor"
)

streams=(
    "streams/bank-balance-streams"
)

# Build services
for service in "${services[@]}"; do
    service_path="$PROJECT_ROOT/$service"
    
    if [ ! -d "$service_path" ]; then
        print_warning "Service directory not found: $service_path"
        continue
    fi
    
    print_status "Building service: $service"
    
    cd "$service_path"
    
    # Clean and compile
    if mvn clean compile; then
        print_status "✅ Successfully compiled $service"
    else
        print_error "❌ Failed to compile $service"
        exit 1
    fi
    
    # Run tests
    if mvn test; then
        print_status "✅ Tests passed for $service"
    else
        print_warning "⚠️  Tests failed for $service (continuing build)"
    fi
    
    # Package
    if mvn package -DskipTests; then
        print_status "✅ Successfully packaged $service"
    else
        print_error "❌ Failed to package $service"
        exit 1
    fi
done

# Build streams
for stream in "${streams[@]}"; do
    stream_path="$PROJECT_ROOT/$stream"
    
    if [ ! -d "$stream_path" ]; then
        print_warning "Stream directory not found: $stream_path"
        continue
    fi
    
    print_status "Building stream: $stream"
    
    cd "$stream_path"
    
    # Clean and compile
    if mvn clean compile; then
        print_status "✅ Successfully compiled $stream"
    else
        print_error "❌ Failed to compile $stream"
        exit 1
    fi
    
    # Run tests
    if mvn test; then
        print_status "✅ Tests passed for $stream"
    else
        print_warning "⚠️  Tests failed for $stream (continuing build)"
    fi
    
    # Package
    if mvn package -DskipTests; then
        print_status "✅ Successfully packaged $stream"
    else
        print_error "❌ Failed to package $stream"
        exit 1
    fi
done

print_status "🎉 All database integration services and streams built successfully!"

# Return to project root
cd "$PROJECT_ROOT"

print_status "Build artifacts location:"
all_components=("${services[@]}" "${streams[@]}")
for component in "${all_components[@]}"; do
    component_path="$PROJECT_ROOT/$component"
    if [ -d "$component_path" ]; then
        jar_file=$(find "$component_path/target" -name "*.jar" -not -name "*-sources.jar" | head -1)
        if [ ! -z "$jar_file" ]; then
            echo "  - $component: $jar_file"
        fi
    fi
done

print_status "🚀 To run services:"
echo "  Services: ./scripts/run-services.sh"
echo "  Streams: ./scripts/run-streams.sh"
echo "  All: docker-compose up -d"

print_status "🗄️  Database setup:"
echo "  MySQL will be automatically initialized with sample data"
echo "  Access Adminer at: http://localhost:8085"
echo "  MySQL credentials: kafka_user/kafka_pass"
