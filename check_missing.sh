#!/bin/bash

# check_missing.sh - Script to check for missing modules between PANOPLY wiki and hydrant directory
# 
# This script compares the modules found in the hydrant directory with the existing wiki pages
# to identify which modules are missing from the wiki documentation.

set -euo pipefail

# Output files
MISSING_TASKS_FILE="missing_tasks.txt"
MISSING_WORKFLOWS_FILE="missing_workflows.txt"
REPORT_FILE="wiki_coverage_report.txt"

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

# Function to check if a wiki page exists
wiki_page_exists() {
    local module_name=$1
    local module_type=$2
    
    # Check for exact match first
    if [[ -f "$WIKI_DIR/${module_type}:-${module_name}.md" ]]; then
        return 0
    fi
    
    # Check for partial matches (some modules might have different naming)
    for file in "$WIKI_DIR"/*.md; do
        if [[ -f "$file" ]]; then
            filename=$(basename "$file")
            if [[ "$filename" == *"${module_name}"* ]]; then
                return 0
            fi
        fi
    done
    
    return 1
}

# Function to check if a directory contains a WDL file
contains_wdl() {
    local dir_path=$1
    
    # Check for .wdl files in the directory
    if find "$dir_path" -maxdepth 1 -name "*.wdl" | grep -q .; then
        return 0  # WDL found
    fi
    
    return 1  # No WDL found
}

# Function to determine module type based on name patterns
determine_module_type() {
    local module_name=$1
    
    # Report modules typically end with "_report"
    if [[ "$module_name" == *"_report" ]]; then
        echo "Report-Modules"
        return
    fi
    
    # Support modules - these are typically utility/helper modules
    case "$module_name" in
        panoply_accumulate|panoply_cmap_annotate|panoply_cna_setup|panoply_download|panoply_harmonize|panoply_nmf_balance_omes|panoply_nmf_assemble_results|panoply_unified_assemble_results|panoply_utils|panoply_libs|panoply_common|panoply_preprocess_gct)
            echo "Support-Modules"
            return
            ;;
    esac
    
    # Data preparation modules - typically data processing/cleaning
    case "$module_name" in
        panoply_normalize_ms_data|panoply_filter|panoply_ptm_normalization|panoply_parse_sm_table|panoply_sampleqc|panoply_cosmo)
            echo "Data-Preparation-Modules"
            return
            ;;
    esac
    
    # Default to Data Analysis modules
    echo "Data-Analysis-Modules"
}

# Function to check tasks directory
check_tasks() {
    print_status $BLUE "Checking tasks directory for missing modules..."
    
    local missing_count=0
    local total_count=0
    local skipped_count=0
    
    # Create temporary file for missing tasks
    > "$MISSING_TASKS_FILE"
    
    echo "# Missing Tasks from Wiki" > "$MISSING_TASKS_FILE"
    echo "# Generated on $(date)" >> "$MISSING_TASKS_FILE"
    echo "" >> "$MISSING_TASKS_FILE"
    
    for task_dir in "$TASKS_DIR"/panoply_*; do
        if [[ -d "$task_dir" ]]; then
            local task_name=$(basename "$task_dir")
            
            # Only check directories that contain WDL files
            if contains_wdl "$task_dir"; then
                local module_type=$(determine_module_type "$task_name")
                total_count=$((total_count + 1))
                
                if ! wiki_page_exists "$task_name" "$module_type"; then
                    missing_count=$((missing_count + 1))
                    print_status $RED "MISSING: $task_name (should be $module_type)" | tee -a "$MISSING_TASKS_FILE"
                    echo "  Expected file: $WIKI_DIR/${module_type}:-${task_name}.md" >> "$MISSING_TASKS_FILE"
                    echo "" >> "$MISSING_TASKS_FILE"
                else
                    print_status $GREEN "FOUND: $task_name ($module_type)"
                fi
            else
                skipped_count=$((skipped_count + 1))
                echo "SKIPPED: $task_name (no WDL file found)"
            fi
        fi
    done
    
    print_status $GREEN "Tasks check complete. Found $missing_count missing modules out of $total_count total (skipped $skipped_count directories without WDL files)."
    missing_tasks=$missing_count # internally set global variable to avoid exit-code issues from set -e
    return 0
}

# Function to check workflows directory
check_workflows() {
    print_status $BLUE "Checking workflows directory for missing pipelines..."
    
    local missing_count=0
    local total_count=0
    local skipped_count=0
    
    # Create temporary file for missing workflows
    > "$MISSING_WORKFLOWS_FILE"
    
    echo "# Missing Workflows from Wiki" > "$MISSING_WORKFLOWS_FILE"
    echo "# Generated on $(date)" >> "$MISSING_WORKFLOWS_FILE"
    echo "" >> "$MISSING_WORKFLOWS_FILE"
    
    for workflow_dir in "$WORKFLOWS_DIR"/panoply_*; do
        if [[ -d "$workflow_dir" ]]; then
            local workflow_name=$(basename "$workflow_dir")
            
            # Only check directories that contain WDL files
            if contains_wdl "$workflow_dir"; then
                total_count=$((total_count + 1))
                
                if ! wiki_page_exists "$workflow_name" "Pipelines"; then
                    missing_count=$((missing_count + 1))
                    print_status $RED "MISSING: $workflow_name (should be Pipelines)" | tee -a "$MISSING_WORKFLOWS_FILE"
                    echo "  Expected file: $WIKI_DIR/Pipelines:-${workflow_name}.md" >> "$MISSING_WORKFLOWS_FILE"
                    echo "" >> "$MISSING_WORKFLOWS_FILE"
                else
                    print_status $GREEN "FOUND: $workflow_name (Pipelines)"
                fi
            else
                skipped_count=$((skipped_count + 1))
                echo "SKIPPED: $workflow_name (no WDL file found)"
            fi
        fi
    done
    
    print_status $GREEN "Workflows check complete. Found $missing_count missing pipelines out of $total_count total (skipped $skipped_count directories without WDL files)."
    missing_workflows=$missing_count # internally set global variable to avoid exit-code issues from set -e
    return 0
}

# Function to generate summary report
generate_report() {
    local missing_tasks=$1
    local missing_workflows=$2
    
    print_status $BLUE "Generating summary report..."
    
    > "$REPORT_FILE"
    
    cat << EOF > "$REPORT_FILE"
# PANOPLY Wiki Coverage Report
Generated on: $(date)

## Summary
- Total missing tasks: $missing_tasks
- Total missing workflows: $missing_workflows
- Total missing items: $((missing_tasks + missing_workflows))

## Missing Tasks
$(cat "$MISSING_TASKS_FILE" 2>/dev/null || echo "No missing tasks found")

## Missing Workflows
$(cat "$MISSING_WORKFLOWS_FILE" 2>/dev/null || echo "No missing workflows found")

## Recommendations
1. Create missing wiki pages for all identified modules
2. Update the appropriate overview pages (Data-Analysis-Modules.md, Data-Preparation-Modules.md, etc.)
3. Update _Sidebar.md to include new modules
4. Ensure consistent naming conventions between hydrant and wiki

## Notes
- Module type classification is based on naming patterns and may need manual verification
- Some modules might have different names in the wiki vs hydrant
- Check for typos or naming variations that might cause false positives
- Only directories containing .wdl files are checked for missing wiki pages
- Utility directories without WDL files (e.g. panoply_utils) are automatically skipped
EOF

    print_status $GREEN "Summary report generated: $REPORT_FILE"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -w             Local directory for PANOPLY Wiki"
    echo "  -p             Local directory for PANOPLY Git"
    echo "  -h, --help     Show this help message"
    echo "  -v, --verbose  Show detailed output"
    echo "  -q, --quiet    Suppress status messages"
    echo ""
    echo "This script checks for missing modules between the PANOPLY wiki and hydrant directory."
    echo "It will generate reports identifying which modules need wiki pages created."
    echo "Note: Only directories containing .wdl files are checked for missing wiki pages."
}

# Main execution
main() {
    print_status $BLUE "PANOPLY Wiki Coverage Checker"
    print_status $BLUE "=============================="
    echo ""
    
    # Check if directories exist
    if [[ ! -d "$WIKI_DIR" ]]; then
        print_status $RED "ERROR: Wiki directory not found: $WIKI_DIR"
        exit 1
    fi
    
    if [[ ! -d "$PANOPLY_DIR" ]]; then
        print_status $RED "ERROR: PANOPLY directory not found: $PANOPLY_DIR"
        exit 1
    fi
    
    print_status $GREEN "Wiki directory: $WIKI_DIR"
    print_status $GREEN "PANOPLY directory: $PANOPLY_DIR"
    echo ""
    
    TASKS_DIR="$PANOPLY_DIR/hydrant/tasks"
    WORKFLOWS_DIR="$PANOPLY_DIR/hydrant/workflows"
    
    # Run checks
    local missing_tasks=0
    local missing_workflows=0
    
    check_tasks # internally sets missing_tasks variable
    
    echo ""
    
    check_workflows # internally sets missing_workflows variable
    
    echo ""
    
    # Generate summary
    generate_report $missing_tasks $missing_workflows
    
    echo ""
    print_status $BLUE "Check complete! Review the generated files:"
    echo "  - $MISSING_TASKS_FILE"
    echo "  - $MISSING_WORKFLOWS_FILE"
    echo "  - $REPORT_FILE"
    
    if [[ $((missing_tasks + missing_workflows)) -gt 0 ]]; then
        print_status $YELLOW "Found missing modules that need wiki pages created."
        exit 1
    else
        print_status $GREEN "All modules have corresponding wiki pages!"
        exit 0
    fi
}

# Parse command line arguments
while getopts "w:p:hvq" opt; do
    case ${opt} in
        w) WIKI_DIR="${OPTARG}";;
        p) PANOPLY_DIR="${OPTARG}";;
        h)
            show_usage
            exit 0
            ;;
        v)
            set -x
            ;;
        q)
            # Redirect output to /dev/null for quiet mode
            exec 1>/dev/null
            ;;
        \?) echo "Invalid Option -${OPTARG}" >&2;;
    esac
done

if [ -z "${WIKI_DIR}" ] || [ -z "${PANOPLY_DIR}" ]; then
    show_usage
    exit 1
fi

# Run main function
main "$@"
