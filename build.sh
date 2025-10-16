#!/bin/bash

# iOS Build Script for AnWellApp
# Usage: ./build.sh [options]
# Options:
#   -s, --simulator    Build for iOS Simulator (default)
#   -d, --device       Build for iOS Device
#   -a, --archive      Create archive for distribution
#   -c, --clean        Clean build folder before building
#   -r, --release      Build in Release configuration (default is Debug)
#   -t, --test         Run tests after building
#   -h, --help         Show this help message

set -e  # Exit on any error

# Default values
BUILD_FOR_SIMULATOR=true
BUILD_FOR_DEVICE=false
CREATE_ARCHIVE=false
CLEAN_BUILD=false
CONFIGURATION="Debug"
RUN_TESTS=false
PROJECT_NAME="AnWellApp"
SCHEME_NAME="AnWellApp"
PROJECT_PATH="./AnWellApp.xcodeproj"
WORKSPACE_PATH="./AnWellApp.xcodeproj/project.xcworkspace"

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

# Function to show help
show_help() {
    echo "iOS Build Script for AnWellApp"
    echo ""
    echo "Usage: ./build.sh [options]"
    echo ""
    echo "Options:"
    echo "  -s, --simulator    Build for iOS Simulator (default)"
    echo "  -d, --device       Build for iOS Device"
    echo "  -a, --archive      Create archive for distribution"
    echo "  -c, --clean        Clean build folder before building"
    echo "  -r, --release      Build in Release configuration (default is Debug)"
    echo "  -t, --test         Run tests after building"
    echo "  -h, --help         Show this help message"
    echo ""
    echo "Examples:"
    echo "  ./build.sh                     # Build for simulator in Debug mode"
    echo "  ./build.sh -d -r               # Build for device in Release mode"
    echo "  ./build.sh -a                  # Create archive for distribution"
    echo "  ./build.sh -c -t               # Clean build and run tests"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -s|--simulator)
            BUILD_FOR_SIMULATOR=true
            BUILD_FOR_DEVICE=false
            shift
            ;;
        -d|--device)
            BUILD_FOR_DEVICE=true
            BUILD_FOR_SIMULATOR=false
            shift
            ;;
        -a|--archive)
            CREATE_ARCHIVE=true
            BUILD_FOR_DEVICE=true
            BUILD_FOR_SIMULATOR=false
            CONFIGURATION="Release"
            shift
            ;;
        -c|--clean)
            CLEAN_BUILD=true
            shift
            ;;
        -r|--release)
            CONFIGURATION="Release"
            shift
            ;;
        -t|--test)
            RUN_TESTS=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            show_help
            exit 1
            ;;
    esac
done

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    print_error "xcodebuild command not found. Please install Xcode."
    exit 1
fi

# Check if project exists
if [ ! -d "$PROJECT_PATH" ]; then
    print_error "Project not found at: $PROJECT_PATH"
    exit 1
fi

print_status "Starting build process for $PROJECT_NAME"
print_status "Configuration: $CONFIGURATION"

# Clean build if requested
if [ "$CLEAN_BUILD" = true ]; then
    print_status "Cleaning build folder..."
    xcodebuild clean \
        -project "$PROJECT_PATH" \
        -scheme "$SCHEME_NAME" \
        -configuration "$CONFIGURATION"
    print_success "Build folder cleaned"
fi

# Function to copy data files to app bundle
copy_data_files() {
    print_status "Copying data files to app bundle..."
    
    # Find the app bundle in build directory (not DerivedData)
    local app_bundle_path="./build/Build/Products/$CONFIGURATION-iphonesimulator/AnWellApp.app"
    
    if [ ! -d "$app_bundle_path" ]; then
        print_warning "App bundle not found at: $app_bundle_path"
        return
    fi
    
    # Remove characters symlink if it exists
    if [ -L "$app_bundle_path/characters" ]; then
        print_status "Removing characters symlink..."
        rm "$app_bundle_path/characters"
    fi
    
    # Copy characters directory properly
    if [ -d "AnWellApp/characters" ]; then
        print_status "Copying characters directory..."
        cp -R "AnWellApp/characters" "$app_bundle_path/" 2>/dev/null || {
            print_warning "Failed to copy characters directory"
            return
        }
        print_success "Copied characters directory to app bundle"
    fi
    
    # Copy config directory properly
    if [ -d "AnWellApp/config" ]; then
        print_status "Copying config directory..."
        # Remove config symlink if it exists
        if [ -L "$app_bundle_path/config" ]; then
            rm "$app_bundle_path/config"
        fi
        cp -R "AnWellApp/config" "$app_bundle_path/" 2>/dev/null || {
            print_warning "Failed to copy config directory"
        }
        print_success "Copied config directory to app bundle"
    fi
    
    # Check if any data files exist that need to be copied
    if [ -f "data.json" ]; then
        cp data.json "$app_bundle_path/" 2>/dev/null || {
            print_warning "Failed to copy data.json file"
            return
        }
        print_success "Copied data.json to app bundle"
    fi
}

# Function to get available iPhone simulator
get_iphone_simulator() {
    # Get the list of available simulators for iOS 18.2 and extract iPhone device IDs
    # First, try to get iOS 18.2 simulators
    local simulator=$(xcrun simctl list devices | grep -A 20 "iOS 18.2" | grep "iPhone" | grep -v "Unavailable" | head -1 | sed -E 's/.*\(([A-F0-9-]+)\).*/\1/')
    
    # If no iOS 18.2 simulators found, try latest available iOS version
    if [ -z "$simulator" ]; then
        simulator=$(xcrun simctl list devices | grep "iPhone" | grep -v "Unavailable" | tail -5 | head -1 | sed -E 's/.*\(([A-F0-9-]+)\).*/\1/')
    fi
    
    # Last resort: any available iPhone simulator
    if [ -z "$simulator" ]; then
        simulator=$(xcrun simctl list devices available | grep "iPhone" | head -1 | sed -E 's/.*\(([A-F0-9-]+)\).*/\1/')
    fi
    
    echo "$simulator"
}

# Function to build for simulator
build_for_simulator() {
    print_status "Building for iOS Simulator..."
    
    # Get available iPhone simulator
    local simulator=$(get_iphone_simulator)
    
    if [ -z "$simulator" ]; then
        print_error "No iPhone simulator found. Please create one in Xcode."
        exit 1
    fi
    
    print_status "Using simulator: $simulator"
    
    xcodebuild build \
        -project "$PROJECT_PATH" \
        -scheme "$SCHEME_NAME" \
        -configuration "$CONFIGURATION" \
        -destination "platform=iOS Simulator,id=$simulator" \
        -derivedDataPath "./build"
    
    print_success "Successfully built for iOS Simulator"
    
    # Copy data files to app bundle
    copy_data_files
}

# Function to build for device
build_for_device() {
    print_status "Building for iOS Device..."
    xcodebuild build \
        -project "$PROJECT_PATH" \
        -scheme "$SCHEME_NAME" \
        -configuration "$CONFIGURATION" \
        -destination "generic/platform=iOS" \
        -derivedDataPath "./build"
    
    print_success "Successfully built for iOS Device"
    
    # Copy data files to app bundle
    copy_data_files
}

# Function to create archive
create_archive() {
    print_status "Creating archive for distribution..."
    
    # Create archives directory if it doesn't exist
    mkdir -p "./archives"
    
    ARCHIVE_PATH="./archives/${PROJECT_NAME}_$(date +%Y%m%d_%H%M%S).xcarchive"
    
    xcodebuild archive \
        -project "$PROJECT_PATH" \
        -scheme "$SCHEME_NAME" \
        -configuration "$CONFIGURATION" \
        -destination "generic/platform=iOS" \
        -archivePath "$ARCHIVE_PATH" \
        -derivedDataPath "./build"
    
    print_success "Archive created at: $ARCHIVE_PATH"
    
    # Optional: Export IPA
    read -p "Do you want to export IPA? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        export_ipa "$ARCHIVE_PATH"
    fi
}

# Function to export IPA
export_ipa() {
    local archive_path=$1
    print_status "Exporting IPA..."
    
    # Create export options plist
    cat > ExportOptions.plist << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>development</string>
    <key>teamID</key>
    <string>YOUR_TEAM_ID</string>
    <key>uploadBitcode</key>
    <false/>
    <key>uploadSymbols</key>
    <true/>
    <key>compileBitcode</key>
    <false/>
</dict>
</plist>
EOF

    mkdir -p "./exports"
    EXPORT_PATH="./exports/${PROJECT_NAME}_$(date +%Y%m%d_%H%M%S)"
    
    xcodebuild -exportArchive \
        -archivePath "$archive_path" \
        -exportPath "$EXPORT_PATH" \
        -exportOptionsPlist ExportOptions.plist
    
    # Clean up temporary plist
    rm ExportOptions.plist
    
    print_success "IPA exported to: $EXPORT_PATH"
}

# Function to run tests
run_tests() {
    print_status "Running tests..."
    
    # Get available iPhone simulator
    local simulator=$(get_iphone_simulator)
    
    if [ -z "$simulator" ]; then
        print_error "No iPhone simulator found. Please create one in Xcode."
        exit 1
    fi
    
    print_status "Using simulator for tests: $simulator"
    
    xcodebuild test \
        -project "$PROJECT_PATH" \
        -scheme "$SCHEME_NAME" \
        -destination "platform=iOS Simulator,id=$simulator" \
        -derivedDataPath "./build"
    
    print_success "Tests completed"
}

# Main build logic
if [ "$CREATE_ARCHIVE" = true ]; then
    create_archive
elif [ "$BUILD_FOR_DEVICE" = true ]; then
    build_for_device
else
    build_for_simulator
fi

# Run tests if requested
if [ "$RUN_TESTS" = true ]; then
    run_tests
fi

# Print build information
print_status "Build Summary:"
echo "  Project: $PROJECT_NAME"
echo "  Configuration: $CONFIGURATION"
if [ "$CREATE_ARCHIVE" = true ]; then
    echo "  Target: Archive for Distribution"
elif [ "$BUILD_FOR_DEVICE" = true ]; then
    echo "  Target: iOS Device"
else
    echo "  Target: iOS Simulator"
fi
echo "  Build artifacts location: ./build"

print_success "Build process completed successfully!"
