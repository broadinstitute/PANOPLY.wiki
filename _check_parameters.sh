#!/bin/bash

# Script to check parameter consistency between documentation files and WDL files
# Usage: 
#   Check single module: _check_parameters.sh -m panoply_blacksheep -w ~/Git/PANOPLY.wiki/ -p ~/Git/panoply-sandbox
#   Check all modules: _check_parameters.sh -w ~/Git/PANOPLY.wiki/ -p ~/Git/panoply-sandbox

set -euo pipefail

# Default values
MODULE_NAME=""
WIKI_DIR=""
PANOPLY_DIR=""
VERBOSE=false

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    local color=$1
    local message=$2
    echo "${color}${message}${NC}"
}

# Function to print colored output to terminal and clean text to file
print_and_log() {
    local color=$1
    local message=$2
    local log_file=$3
    
    # Print colored message to terminal
    print_status "$color" "$message"
    
    # Write clean message to log file (without color codes)
    echo "$message" >> "$log_file"
}


# Function to print usage
print_usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Options:
    -m MODULE_NAME    Check only the specified module (e.g., panoply_blacksheep)
    -w WIKI_DIR       Directory containing documentation .md files
    -p PANOPLY_DIR    Directory containing PANOPLY WDL files
    -v               Verbose output
    -h               Show this help message

Examples:
    $0 -m panoply_blacksheep -w ~/Git/PANOPLY.wiki/ -p ~/Git/panoply-sandbox
    $0 -w ~/Git/PANOPLY.wiki/ -p ~/Git/panoply-sandbox
EOF
}

# Parse command line arguments
while getopts "m:w:p:vh" opt; do
    case $opt in
        m) MODULE_NAME="$OPTARG" ;;
        w) WIKI_DIR="$OPTARG" ;;
        p) PANOPLY_DIR="$OPTARG" ;;
        v) VERBOSE=true ;;
        h) print_usage; exit 0 ;;
        \?) print_usage; exit 1 ;;
    esac
done

# Check required arguments
if [[ -z "$WIKI_DIR" || -z "$PANOPLY_DIR" ]]; then
    print_status $RED "Error: Both -w (WIKI_DIR) and -p (PANOPLY_DIR) are required"
    print_usage
    exit 1
fi

# Validate directories exist
if [[ ! -d "$WIKI_DIR" ]]; then
    print_status $RED "Error: WIKI_DIR '$WIKI_DIR' does not exist"
    exit 1
fi

if [[ ! -d "$PANOPLY_DIR" ]]; then
    print_status $RED "Error: PANOPLY_DIR '$PANOPLY_DIR' does not exist"
    exit 1
fi

# Set up directory paths
TASKS_DIR="$PANOPLY_DIR/hydrant/tasks"
WORKFLOWS_DIR="$PANOPLY_DIR/hydrant/workflows"

if [[ ! -d "$TASKS_DIR" ]]; then
    print_status $RED "Error: TASKS_DIR '$TASKS_DIR' does not exist"
    exit 1
fi

if [[ ! -d "$WORKFLOWS_DIR" ]]; then
    print_status $RED "Error: WORKFLOWS_DIR '$WORKFLOWS_DIR' does not exist"
    exit 1
fi

# Function to extract parameters from WDL file
extract_wdl_params() {
    local wdl_file="$1"
    local param_type="$2"  # "input" or "output"
    
    if [[ ! -f "$wdl_file" ]]; then
        return 1
    fi

    local is_workflow=false
    if [[ $(grep -cn "task .* {" "$wdl_file") != 1 ]]; then
        # if we have a workflow with multiple tasks
        local is_workflow=true
    fi

    if [[ "$is_workflow" == "true" ]]; then
        local input_start=$(($(grep -n "workflow .* {" "$wdl_file" | cut -d: -f1)+1))
        # get (first) call to tasks
        local input_end=$(($(grep -n -m 1 "call .* {" "$wdl_file" | cut -d: -f1)-1))
        if [[ input_end -eq -1 ]]; then # if there is no call, check for scatter
            local input_end=$(($(grep -n "scatter " "$wdl_file" | cut -d: -f1)-1))
        fi
        if [[ input_end -eq -1 ]]; then # if there is no call, check for scatter
            print_status $YELLOW "⚠️  Error in WDL formatting ('$module_name')..."
            return 1
        fi
        # get output start
        local output_start=$(($(grep -n "output {" "$wdl_file" | cut -d: -f1 | tail -n 1)+1))
    else
        # otherwise, use the values from the first task
        local input_start=$(($(grep -n "task .* {" "$wdl_file" | cut -d: -f1)+1))
        local input_end=$(($(grep -n "command {" "$wdl_file" | cut -d: -f1)-1))
        if [[ input_end -eq -1 ]]; then # if there is no command {, check for command <<<
            local input_end=$(($(grep -En "command +?<<<" "$wdl_file" | cut -d: -f1)-1))
        fi
        # get output start
        local output_start=$(($(grep -n "output {" "$wdl_file" | cut -d: -f1)+1))
    fi

    # get all possible output ends, then find the first one that occurs after output_start
    local output_ends=$(grep -n "^[[:space:]]*}[[:space:]]*$" "$wdl_file" | cut -d: -f1 | sort -nu) 
    for end in $output_ends; do
        if [[ end -gt $output_start ]]; then # grab first end that is greater than output_start
            local output_end=$(($end-1))
            break
        fi
    done

    
    # Extract input parameters
    if [[ "$param_type" == "input" ]]; then
        # Look for inputs in WDL
        sed -n "${input_start},${input_end}p" "$wdl_file" |
        grep -E  "^[[:space:]]*([A-Za-z0-9_\?]+\[?[A-Za-z0-9_\?]*\[?[A-Za-z0-9_\?]*\]?,?\[?[A-Za-z0-9_\?]*\]?\]?.?)[[:space:]]+([[A-Za-z0-9_]+)(.*)" | \
        sed -E 's/^[[:space:]]*([A-Za-z0-9_\?]+\[?[A-Za-z0-9_\?]*\[?[A-Za-z0-9_\?]*\]?,?\[?[A-Za-z0-9_\?]*\]?\]?.?)[[:space:]]+([[A-Za-z0-9_]+)(.*)/\2/' | \
        grep -Ev "memory|disk_space|num_threads|num_preemptions" | \
        sort -u
    elif [[ "$param_type" == "output" ]]; then
        # Look for output declarations in WDL
        sed -n "${output_start},${output_end}p" "$wdl_file" |
        grep -E  "^[[:space:]]*([A-Za-z0-9_\?]+\[?[A-Za-z0-9_\?]*\[?[A-Za-z0-9_\?]*\]?,?\[?[A-Za-z0-9_\?]*\]?\]?.?)[[:space:]]+([[A-Za-z0-9_]+)(.*)" | \
        sed -E "s/^[[:space:]]*([A-Za-z0-9_\?]+\[?[A-Za-z0-9_\?]*\[?[A-Za-z0-9_\?]*\]?,?\[?[A-Za-z0-9_\?]*\]?\]?.?)[[:space:]]+([[A-Za-z0-9_]+)(.*)/\2/" | \
        sort -u
    fi
}

# Function to extract parameters from documentation file with positional awareness
extract_doc_params() {
    local doc_file="$1"
    local param_type="$2"  # "input" or "output"
    
    if [[ ! -f "$doc_file" ]]; then
        return 1
    fi
    
    # Find the line numbers of key section headers
    local input_start=$(grep -n "^#* Input" "$doc_file" | cut -d: -f1)
    local output_start=$(grep -n "^#* Output" "$doc_file" | cut -d: -f1)
    
    if [[ -z "$input_start" ]]; then
        print_status $YELLOW "Warning: No '## Input' section found in $doc_file" >&2
        return 1
    fi
    
    if [[ -z "$output_start" ]]; then
        print_status $YELLOW "Warning: No '## Output' section found in $doc_file" >&2
        return 1
    fi
    
    # Extract parameters based on their position relative to section headers
    if [[ "$param_type" == "input" ]]; then
        sed -n "${input_start},${output_start}p" "$doc_file" | \
        grep -E  "^[[:space:]]*[\*-][[:space:]]+\`\`\`[A-Za-z_][A-Za-z0-9_]*\`\`\`:*" | \
        sed -E 's/^[[:space:]]*[\*-][[:space:]]+\`\`\`([A-Za-z_][A-Za-z0-9_]*)\`\`\`:*.*/\1/' | \
        sort -u
    elif [[ "$param_type" == "output" ]]; then
        sed -n "${output_start},\$p" "$doc_file" | \
        grep -E  "^[[:space:]]*[\*-][[:space:]]+\`\`\`[A-Za-z_][A-Za-z0-9_]*\`\`\`:*" | \
        sed -E 's/^[[:space:]]*[\*-][[:space:]]+\`\`\`([A-Za-z_][A-Za-z0-9_]*)\`\`\`:*.*/\1/' | \
        sort -u
    fi
}

# # Function to determine if a parameter is required or optional based on position
# get_param_requirement_status() {
#     local doc_file="$1"
#     local param_name="$2"
    
#     # Find the line numbers of required/optional input headers
#     local required_start=$(grep -n "^#* *[Rr]equired [Ii]nputs:" "$doc_file" | cut -d: -f1)
#     local optional_start=$(grep -n "^#* *[Oo]ptional [Ii]nputs:" "$doc_file" | cut -d: -f1)
    
#     # If neither header exists, we can't determine requirement status
#     if [[ -z "$required_start" && -z "$optional_start" ]]; then
#         echo "unknown"
#         return
#     fi
    
#     # Find the line number of the parameter
#     local param_line=$(grep -n "```${param_name#input_}```:" "$doc_file" | cut -d: -f1)
    
#     if [[ -z "$param_line" ]]; then
#         echo "unknown"
#         return
#     fi
    
#     # Determine if parameter is in required or optional section
#     if [[ -n "$required_start" && -n "$optional_start" ]]; then
#         # Both headers exist - check position
#         if [[ $param_line -gt $required_start && $param_line -lt $optional_start ]]; then
#             echo "required"
#         elif [[ $param_line -gt $optional_start ]]; then
#             echo "optional"
#         else
#             echo "unknown"
#         fi
#     elif [[ -n "$required_start" ]]; then
#         # Only required header exists
#         if [[ $param_line -gt $required_start ]]; then
#             echo "required"
#         else
#             echo "unknown"
#         fi
#     elif [[ -n "$optional_start" ]]; then
#         # Only optional header exists
#         if [[ $param_line -gt $optional_start ]]; then
#             echo "optional"
#         else
#             echo "unknown"
#         fi
#     fi
# }

# # Function to check if a parameter is required in WDL
# is_required_in_wdl() {
#     local wdl_file="$1"
#     local param_name="$2"
    
#     # Remove "input_" prefix for WDL lookup
#     local wdl_param="${param_name#input_}"
    
#     # Check if parameter has a default value (optional) or is required
#     if grep -q "^[[:space:]]*$wdl_param[[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=[[:space:]*]" "$wdl_file"; then
#         echo "optional"
#     else
#         echo "required"
#     fi
# }

# Function to check parameter consistency for a single module
check_module_params() {
    local module_name="$1"
    local doc_file="$2"
    local wdl_file="$3"
    
    print_status $BLUE "Checking module: $module_name"
    print_status $NC "Documentation: $doc_file"
    print_status $NC "WDL: $wdl_file"
    print_status $BLUE "----------------------------------------"
    
    local has_errors=false
    
    # Extract parameters from both sources
    local wdl_inputs=$(extract_wdl_params "$wdl_file" "input")
    local wdl_outputs=$(extract_wdl_params "$wdl_file" "output")
    local doc_inputs=$(extract_doc_params "$doc_file" "input")
    local doc_outputs=$(extract_doc_params "$doc_file" "output")
    
    # Check input parameters
    print_status $BLUE "Input Parameters:"
    
    # Find missing in documentation
    echo "$wdl_inputs" | sort > /tmp/wdl_inputs.tmp
    echo "$doc_inputs" | sort > /tmp/doc_inputs.tmp
    local missing_in_doc=$(comm -23 /tmp/wdl_inputs.tmp /tmp/doc_inputs.tmp)
    if [[ -n "$missing_in_doc" ]]; then
        print_status $RED "  ❌ Missing in documentation:"
        print_status $RED "$missing_in_doc" | sed 's/^/    /'
        has_errors=true
    fi
    
    # Find missing in WDL
    local missing_in_wdl=$(comm -13 /tmp/wdl_inputs.tmp /tmp/doc_inputs.tmp)
    if [[ -n "$missing_in_wdl" ]]; then
        print_status $RED "  ❌ Missing in WDL:"
        print_status $RED "$missing_in_wdl" | sed 's/^/    /'
        has_errors=true
    fi
    
    # # Check required/optional consistency
    # if [[ -n "$doc_inputs" ]]; then
    #     print_status $BLUE "  Checking required/optional consistency..."
        
    #     # Check if required/optional headers exist
    #     local has_required_header=$(grep -q "^#* *[Rr]equired [Ii]nputs:" "$doc_file" && echo "true" || echo "false")
    #     local has_optional_header=$(grep -q "^#* *[Oo]ptional [Ii]nputs:" "$doc_file" && echo "true" || echo "false")
        
    #     if [[ "$has_required_header" == "false" && "$has_optional_header" == "false" ]]; then
    #         echo "    ⚠️  Required vs Optional headers not specified in this module - skipping consistency check"
    #     else
    #         for param in $doc_inputs; do
    #             local wdl_required=$(is_required_in_wdl "$wdl_file" "$param")
    #             local doc_required=$(get_param_requirement_status "$doc_file" "$param")
                
    #             if [[ "$wdl_required" != "$doc_required" && "$doc_required" != "unknown" ]]; then
    #                 echo "    ⚠️  $param: WDL=$wdl_required, Doc=$doc_required"
    #             fi
    #         done
    #     fi
    # fi
    
    # Check output parameters
    print_status $BLUE "Output Parameters:"
    
    # Find missing in documentation
    echo "$wdl_outputs" | sort > /tmp/wdl_outputs.tmp
    echo "$doc_outputs" | sort > /tmp/doc_outputs.tmp
    local missing_in_doc=$(comm -23 /tmp/wdl_outputs.tmp /tmp/doc_outputs.tmp)
    if [[ -n "$missing_in_doc" ]]; then
        print_status $RED "  ❌ Missing in documentation:"
        print_status $RED "$missing_in_doc" | sed 's/^/    /'
        has_errors=true
    fi
    
    # Find missing in WDL
    local missing_in_wdl=$(comm -13 /tmp/wdl_outputs.tmp /tmp/doc_outputs.tmp)
    if [[ -n "$missing_in_wdl" ]]; then
        print_status $RED "  ❌ Missing in WDL:"
        print_status $RED "$missing_in_wdl" | sed 's/^/    /'
        has_errors=true
    fi
    
    # Clean up temporary files
    rm -f /tmp/wdl_inputs.tmp /tmp/doc_inputs.tmp /tmp/wdl_outputs.tmp /tmp/doc_outputs.tmp
    
    if [[ "$has_errors" == "true" ]]; then
        echo ""
        # print_status $RED "  ❌ Module has parameter inconsistencies"
        return 1
    else
        echo ""
        print_status $GREEN "  ✅ All parameters are consistent"
        return 0
    fi
    
    echo ""
}

# Main execution
main() {
    print_status $BLUE "PANOPLY Parameter Consistency Checker"
    print_status $BLUE "===================================="
    print_status $NC "WIKI_DIR: $WIKI_DIR"
    print_status $NC "PANOPLY_DIR: $PANOPLY_DIR"
    print_status $NC ""
    
    local total_modules=0
    local failed_modules=0
    
    if [[ -n "$MODULE_NAME" ]]; then
        local doc_files=$(find "$WIKI_DIR" -maxdepth 1 -name "*:-${MODULE_NAME}.md" -type f)
    else
        local doc_files=$(find "$WIKI_DIR" -maxdepth 1 -name "*:-*.md" -type f)
    fi
    
    for doc_file in $doc_files; do
        # Extract module name from filename
        local module_name=$(basename "$doc_file" | sed -E 's/.*:-(panoply_[^.]+)\.md/\1/')
        
        # Check if WDL exists
        local wdl_file="$TASKS_DIR/$module_name/$module_name.wdl"
        if [[ ! -f "$wdl_file" ]]; then
            wdl_file="$WORKFLOWS_DIR/$module_name/$module_name.wdl"
            if [[ -f "$wdl_file" ]]; then
                print_status $YELLOW "⚠️  Skipping Workflow WDLs ('$module_name')..."
                echo ""
                continue
            fi
        fi
        
        if [[ $module_name == "panoply_cosmo" ]]; then
            print_status $YELLOW "⚠️  Skipping '$module_name' WDL (complex formatting)..."
            echo ""
            continue
        fi

        if [[ -f "$wdl_file" ]]; then
            ((total_modules++))
            if ! check_module_params "$module_name" "$doc_file" "$wdl_file"; then
                ((failed_modules++))
            fi
            echo ""
        else
            print_status $YELLOW "⚠️  Module '$module_name': WDL file not found, skipping..."
            echo ""
        fi
    done
    
    print_status $BLUE "===================================="
    print_status $BLUE "Summary:"
    print_status $NC "Total modules checked: $total_modules"
    print_status $NC "Failed modules: $failed_modules"
    print_status $NC "Successful modules: $((total_modules - failed_modules))"
    
    if [[ $failed_modules -gt 0 ]]; then
        exit 0 # always exit 0, even if there are "failed" modules
    else
        exit 0
    fi
}

# Run main function
main "$@"
