#!/bin/bash

# iOS Run Script for AnWellApp
# Usage: ./run.sh [options]
# Options:
#   -d, --device       Run on iOS Device (default is Simulator)
#   -r, --release      Run in Release configuration (default is Debug)
#   -s, --simulator    Specify simulator device (e.g., "iPhone 16 Pro")
#   -l, --logs         Show logs after launching the app
#   -h, --help         Show this help message

set -e  # Exit on any error

# Default values
RUN_ON_DEVICE=false
CONFIGURATION="Debug"
SIMULATOR_DEVICE="iPhone 16"
SHOW_LOGS=false
PROJECT_NAME="AnWellApp"
SCHEME_NAME="AnWellApp"
PROJECT_PATH="./AnWellApp.xcodeproj"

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
    echo "iOS Run Script for AnWellApp"
    echo ""
    echo "Usage: ./run.sh [options]"
    echo ""
    echo "Options:"
    echo "  -d, --device       Run on iOS Device (default is Simulator)"
    echo "  -r, --release      Run in Release configuration (default is Debug)"
    echo "  -s, --simulator    Specify simulator device (e.g., \"iPhone 16 Pro\")"
    echo "  -l, --logs         Show logs after launching the app"
    echo "  -h, --help         Show this help message"
    echo ""
    echo "Examples:"
    echo "  ./run.sh                           # Run on iPhone 16 simulator"
    echo "  ./run.sh -s \"iPhone 16 Pro\"       # Run on iPhone 16 Pro simulator"
    echo "  ./run.sh -d                        # Run on connected device"
    echo "  ./run.sh -r                        # Run in Release mode"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -d|--device)
            RUN_ON_DEVICE=true
            shift
            ;;

        -r|--release)
            CONFIGURATION="Release"
            shift
            ;;
        -s|--simulator)
            SIMULATOR_DEVICE="$2"
            shift 2
            ;;
        -l|--logs)
            SHOW_LOGS=true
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

print_status "Starting run process for $PROJECT_NAME"
print_status "Configuration: $CONFIGURATION"



# Function to copy data files to app bundle
copy_data_files() {
    local app_bundle_path="$1"
    
    print_status "Copying data files to app bundle..."
    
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
        cp "data.json" "$app_bundle_path/" 2>/dev/null || {
            print_warning "Failed to copy data.json file"
            return
        }
        print_success "Copied data.json to app bundle"
    fi
}

# Function to get available iPhone simulator
get_iphone_simulator() {
    # Get the list of available simulators and extract iPhone device IDs
    # The format is: "iPhone 16 Pro (42922C65-8541-476D-8734-F2BB1672F850) (Shutdown)"
    local simulator=$(xcrun simctl list devices | grep "iPhone" | grep -v "Unavailable" | head -1 | sed 's/.*(\([A-F0-9-]*\)).*/\1/')
    
    # If still empty, use a specific iPhone 16 ID as fallback
    if [ -z "$simulator" ]; then
        simulator="50083BB0-3005-4809-894E-7A411459A855"  # iPhone 16 ID
    fi
    
    echo "$simulator"
}

# Function to get available simulators
get_simulators() {
    xcrun simctl list devices | grep "iPhone\|iPad" | grep -v "Unavailable"
}

# Function to find simulator UDID
find_simulator_udid() {
    local device_name="$1"
    xcrun simctl list devices | grep "$device_name" | head -1 | sed 's/.*(\([A-F0-9-]*\)).*/\1/'
}

# Function to run on simulator
run_on_simulator() {
    print_status "Running on iOS Simulator"
    
    # Get available iPhone simulator
    local simulator_udid=$(get_iphone_simulator)
    
    if [ -z "$simulator_udid" ]; then
        print_error "No iPhone simulator found. Please create one in Xcode."
        exit 1
    fi
    
    print_status "Using simulator: $simulator_udid"
    
    # Boot simulator if not already booted
    local sim_state=$(xcrun simctl list devices | grep "$simulator_udid" | grep -o "Booted\|Shutdown")
    if [ "$sim_state" != "Booted" ]; then
        print_status "Booting simulator..."
        xcrun simctl boot "$simulator_udid"
        sleep 3
    fi
    
    # Run app (assuming it's already built)
    print_status "Running app on simulator..."
    
    # Look for existing app bundle in build directory
    local app_path="./build/Build/Products/Debug-iphonesimulator/AnWellApp.app"
    
    if [ -d "$app_path" ]; then
        # Copy data files to app bundle before installation
        copy_data_files "$app_path"
        
        print_status "Installing app on simulator..."
        xcrun simctl install "$simulator_udid" "$app_path"
        
        print_status "Launching app..."
        xcrun simctl launch "$simulator_udid" "pedman.AnWellApp"
        
        print_success "App launched successfully on iPhone Simulator!"
        
        # Open Simulator.app if not already open
        if ! pgrep -f "Simulator.app" > /dev/null; then
            print_status "Opening Simulator.app..."
            open -a Simulator
        fi
        
        # Show logs if requested
        if [ "$SHOW_LOGS" = true ]; then
            print_status "Starting to show app logs..."
            sleep 2  # Give the app a moment to start
            print_status "Use 'xcrun simctl spawn $simulator_udid log stream --predicate \"subsystem contains 'pedman.AnWellApp'\"' to view logs"
        fi
    else
        print_error "App bundle not found at: $app_path"
        print_error "Please run ./build.sh first to build the app"
        exit 1
    fi
}

# Function to run on device
run_on_device() {
    print_status "Running on iOS Device"
    
    # Check for connected devices
    local devices=$(xcrun xctrace list devices 2>/dev/null | grep -E "iPhone|iPad" | grep -v "Simulator" | head -5)
    
    if [ -z "$devices" ]; then
        print_error "No iOS devices connected. Please connect a device and trust this computer."
        exit 1
    fi
    
    print_status "Connected devices:"
    echo "$devices"
    
    # Run on device (assuming it's already built)
    print_status "Running on device..."
    
    # Look for existing app bundle in build directory
    local app_path="./build/Build/Products/$CONFIGURATION-iphoneos/AnWellApp.app"
    
    if [ -d "$app_path" ]; then
        print_success "App bundle found"
        print_status "Please manually install and run the app on your device using Xcode"
        print_status "Or use: xcodebuild install -project \"$PROJECT_PATH\" -scheme \"$SCHEME_NAME\""
    else
        print_error "App bundle not found at: $app_path"
        print_error "Please run ./build.sh first to build the app"
        exit 1
    fi
}

# Main execution
if [ "$RUN_ON_DEVICE" = true ]; then
    run_on_device
else
    run_on_simulator
fi

# Print summary
print_status "Run Summary:"
echo "  Project: $PROJECT_NAME"
echo "  Configuration: $CONFIGURATION"
if [ "$RUN_ON_DEVICE" = true ]; then
    echo "  Target: iOS Device"
else
    echo "  Target: iPhone Simulator"
fi
echo "  Note: Run ./build.sh first to build the app"

print_success "Run process completed successfully!"
