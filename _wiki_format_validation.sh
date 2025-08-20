#!/bin/bash

# check_wiki_format.sh - Comprehensive PANOPLY wiki maintenance and validation script
# 
# This script performs comprehensive validation of the wiki structure:
# 1. Checks that all modules appear in _Sidebar.md
# 2. Checks that all _Sidebar.md references exist as files
# 3. Checks that all internal references within module files exist
# 4. Lists all references TO a given module
# 5. Identifies orphaned files and broken links
# 6. Checks for missing modules between wiki and hydrant directory
# 7. Validates filename vs title consistency

set -e

OUTPUT_DIR="_wiki_format_validation"
# Output files
SIDEBAR_ISSUES_FILE="${OUTPUT_DIR}/sidebar_issues.txt"
REFERENCE_ISSUES_FILE="${OUTPUT_DIR}/reference_issues.txt"
ORPHANED_FILES_FILE="${OUTPUT_DIR}/orphaned_files.txt"
FILENAME_TITLE_ISSUES_FILE="${OUTPUT_DIR}/filename_title_issues.txt"
MISSING_TASKS_FILE="${OUTPUT_DIR}/missing_tasks.txt"
MISSING_WORKFLOWS_FILE="${OUTPUT_DIR}/missing_workflows.txt"
WIKI_FORMAT_REPORT="${OUTPUT_DIR}/wiki_format_report.txt"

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

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS] [WIKI_DIR]"
    echo ""
    echo "Options:"
    echo "  -h, --help     Show this help message"
    echo "  -v, --verbose  Show detailed output"
    echo "  -q, --quiet    Suppress status messages"
    echo "  -w WIKI_DIR    Local directory for PANOPLY Wiki (for format-validation checks)"
    echo "  -p PANOPLY_DIR Local directory for PANOPLY Git (for missing module checks)"
    echo "  -m MODULE      Check references to specific module (e.g., -m panoply_nmf)"
    echo "  -o             Turn on orphaned files check (default is off)"
    echo "  -s             Skip missing module checks (wiki vs hydrant comparison)"
    echo "  -f             Skip wiki format checks (only run missing module checks)"
    echo ""
    echo ""
    echo "Examples:"
    echo "  $0 -m panoply_nmf                           # Check references to specific module"
    echo "  $0 -m panoply_nmf -w /path/to/wiki          # Both options"
    echo "  $0 -w /path/to/wiki -p /path/to/panoply     # Check missing modules"
    echo "  $0 -w /path/to/wiki -s                      # Skip missing module checks"
    echo "  $0 -f -w /path/to/wiki -p /path/to/panoply  # Only check missing modules"
    echo ""
    echo "This script performs comprehensive wiki maintenance including format validation and missing module detection."
}

# Function to extract module names from _Sidebar.md
extract_sidebar_modules() {
    local sidebar_file="$1"
    local temp_file=$(mktemp)
    
    # Extract all module references from sidebar
    grep -o '\[[^]]*\]([^)]*)' "$sidebar_file" | sed 's/.\///g' | sed 's/\[[^]]*\]//g' | sed 's/(//g' | sed 's/)//g' | sed 's/%3A/:/g' | sed 's/$/.md/g' > "$temp_file"
    
    # # Also extract module names from the link text
    # grep -o '\[[^]]*\]' "$sidebar_file" | sed 's/\[//g' | sed 's/\]//g' >> "$temp_file"
    
    # Remove duplicates and sort
    sort -u "$temp_file"
    
    # Clean up
    rm "$temp_file"
}

# Function to get all .md files in wiki directory
get_wiki_files() {
    find "$WIKI_DIR" -name "*.md" -type f | while read -r file; do
        basename "$file" .md
    done | sort -u
}

# Function to check if a file exists
file_exists() {
    local module_name="$1"
    local module_type="$2"
    
    if [[ -f "$WIKI_DIR/${module_type}:-${module_name}.md" ]]; then
        return 0
    fi
    
    # Check for exact match without module type
    if [[ -f "$WIKI_DIR/${module_name}.md" ]]; then
        return 0
    fi
    
    return 1
}

# Function to check sidebar consistency
check_sidebar_consistency() {
    print_status $BLUE "Checking _Sidebar.md consistency..."
    
    local sidebar_file="$WIKI_DIR/_Sidebar.md"
    local sidebar_modules=()
    local wiki_files=()
    local missing_from_sidebar=0
    local missing_files=0
    
    # Create output file
    > "$SIDEBAR_ISSUES_FILE"
    echo "# Sidebar Consistency Issues" > "$SIDEBAR_ISSUES_FILE"
    echo "# Generated on $(date)" >> "$SIDEBAR_ISSUES_FILE"
    echo "" >> "$SIDEBAR_ISSUES_FILE"
    
    # Extract modules from sidebar, and wiki files from wiki directory
    IFS=' ' read -r -a sidebar_modules <<< "$(extract_sidebar_modules "$sidebar_file" | tr '\n' ' ')"
    IFS=' ' read -r -a wiki_files <<< "$(get_wiki_files | tr '\n' ' ')"
    
    echo "Found ${#sidebar_modules[@]} modules in sidebar"
    echo "Found ${#wiki_files[@]} .md files in wiki (including _Sidebar.md)"
    echo ""
    
    # Check for modules in sidebar that don't exist as files
    echo "Checking sidebar references..." >> "$SIDEBAR_ISSUES_FILE"
    for module in "${sidebar_modules[@]}"; do
        if [[ -n "$module" ]]; then
            local found=false # reset found variable
            
            if [[ -f "$WIKI_DIR/$module" ]]; then
                found=true
            fi
            
            if [[ "$found" == false ]]; then
                missing_files=$((missing_files + 1))
                echo "MISSING FILE: $module (referenced in sidebar but file doesn't exist)" | tee -a "$SIDEBAR_ISSUES_FILE"
            fi
        fi
    done
    
    # Check for wiki files that aren't in sidebar
    echo "" >> "$SIDEBAR_ISSUES_FILE"
    echo "Checking for files not in sidebar..." >> "$SIDEBAR_ISSUES_FILE"
    for file in "${wiki_files[@]}"; do
        if [[ -n "$file" && "$file" != "_Sidebar" ]]; then
            local found=false
            for module in "${sidebar_modules[@]}"; do
                #echo "Checking $file.md against $module"
                if [[ "$file".md == "$module" ]]; then
                    found=true
                    break
                fi
            done
            
            if [[ "$found" == false ]]; then
                missing_from_sidebar=$((missing_from_sidebar + 1))
                echo "MISSING FROM SIDEBAR: $file (file exists but not in sidebar)" | tee -a "$SIDEBAR_ISSUES_FILE"
            fi
        fi
    done
    
    sidebar_issues=$((missing_files + missing_from_sidebar)) # set globally to avoid return errors
    if [[ "$sidebar_issues" -gt 0 ]]; then COLOR=$YELLOW; else COLOR=$GREEN; fi
    print_status $COLOR "Sidebar check complete. Found $missing_files missing files and $missing_from_sidebar files not in sidebar."
    echo ""
    return 0
}

# Function to check internal references within module files
check_internal_references() {
    print_status $BLUE "Checking internal references within module files..."
    
    local broken_refs=0
    local total_refs=0
    
    # Create output file
    > "$REFERENCE_ISSUES_FILE"
    echo "# Internal Reference Issues" > "$REFERENCE_ISSUES_FILE"
    echo "# Generated on $(date)" >> "$REFERENCE_ISSUES_FILE"
    echo "" >> "$REFERENCE_ISSUES_FILE"
    
    # Check each .md file for internal references
    while read -r file; do
        local filename=$(basename "$file")
        if [[ "$filename" == "_Sidebar.md" ]]; then
            continue  # Skip sidebar file
        fi
        
        # Extract all internal links from the file
        while read -r link; do
            local link_text=$(echo "$link" | sed 's/\[\([^]]*\)\].*/\1/')
            local link_target=$(echo "$link" | sed 's/.*(\([^)]*\))/\1/')
            
            # Skip if link target is empty or just an anchor
            if [[ -z "$link_target" || "$link_target" == "#" ]]; then
                continue
            fi
            
            # Check if this is a link we should validate
            local should_check=false
            
            # Check for local wiki references (e.g., './Support-Modules:-panoply_accumulate')
            if [[ "$link_target" == ./* ]] || [[ "$link_target" == *":-"* ]]; then
                should_check=true
            fi
            
            # Check for GitHub wiki references (e.g., 'https://github.com/broadinstitute/PANOPLY/wiki/*')
            if [[ "$link_target" == https://github.com/broadinstitute/PANOPLY/wiki/* ]]; then
                should_check=true
                # Extract the wiki path from the GitHub URL
                link_target=$(echo "$link_target" | sed 's|https://github.com/broadinstitute/PANOPLY/wiki/||')
            fi
            
            # Skip external links that don't match our criteria
            if [[ "$should_check" == false ]]; then
                continue
            fi
            
            total_refs=$((total_refs + 1))
            
            # Clean up the link target for local checking
            link_target=$(echo "$link_target" | sed 's/%3A/:/' | sed 's/\.md$//' | sed 's/#.*$//')
            
            # Check if target file exists
            local target_exists=false
            if [[ -f "$WIKI_DIR/${link_target}.md" ]]; then
                target_exists=true
            elif [[ -f "$WIKI_DIR/${link_target}" ]]; then
                target_exists=true
            fi
            
            if [[ "$target_exists" == false ]]; then
                broken_refs=$((broken_refs + 1))
                print_and_log $RED "BROKEN REFERENCE: In $filename, link '$link_text' points to '$link_target' which doesn't exist" "$REFERENCE_ISSUES_FILE"
            fi
        done <<< "$(grep -o '\[[^]]*\]([^)]*)' "$file")"
    done <<< "$(find "$WIKI_DIR" -name "*.md" -type f)"
    
    if [[ "$broken_refs" -gt 0 ]]; then COLOR=$YELLOW; else COLOR=$GREEN; fi
    print_status $COLOR "Internal references check complete. Found $broken_refs broken references out of $total_refs total."
    echo ""
    reference_issues=$broken_refs # set globally to avoid return errors
    return 0
}

# Function to find all references to a specific module
find_module_references() {
    local module_name="$1"
    
    print_status $BLUE "Finding all references to module: $module_name"
    
    echo ""
    echo "Files that reference '$module_name':"
    echo "=================================="
    
    # Find all files that contain references to the module
    local ref_count=0
    while read -r file; do
        local filename=$(basename "$file")
        if grep -q "$module_name" "$file"; then
            ref_count=$((ref_count + 1))
            echo "  $filename"
            
            # Show the specific lines with references
            while read -r line; do
                echo "    Line $line"
            done <<< "$(grep -n "$module_name" "$file")"
        fi
    done <<< "$(find "$WIKI_DIR" -name "*.md" -type f)"
    
    echo ""
    echo "Total files referencing '$module_name': $ref_count"
}

# Function to find orphaned files
find_orphaned_files() {
    print_status $BLUE "Finding orphaned files..."
    
    local orphaned_count=0
    
    # Create output file
    > "$ORPHANED_FILES_FILE"
    echo "# Orphaned Files" > "$ORPHANED_FILES_FILE"
    echo "# Generated on $(date)" >> "$ORPHANED_FILES_FILE"
    echo "" >> "$ORPHANED_FILES_FILE"
    
    # Check each .md file to see if it's referenced anywhere
    while read -r file; do
        local filename=$(basename "$file" .md)
        if [[ "$filename" == "_Sidebar" ]]; then
            continue  # Skip sidebar file
        fi
        
        # Check if this file is referenced in any other file
        local referenced=false
        while read -r other_file; do
            if [[ "$file" != "$other_file" ]]; then
                if grep -q "$filename" "$other_file"; then
                    referenced=true
                    break
                fi
            fi
        done <<< "$(find "$WIKI_DIR" -name "*.md" -type f)"
        
        if [[ "$referenced" == false ]]; then
            orphaned_count=$((orphaned_count + 1))
            echo "ORPHANED: $filename.md (not referenced by any other file)" | tee -a "$ORPHANED_FILES_FILE"
        fi
    done <<< "$(find "$WIKI_DIR" -name "*.md" -type f)"
    
    if [[ "$orphaned_count" -gt 0 ]]; then COLOR=$YELLOW; else COLOR=$GREEN; fi
    print_status $COLOR "Orphaned files check complete. Found $orphaned_count orphaned files."
    orphaned_files=$orphaned_count # set globally to avoid return errors
    return 0
}

# Function to check filename vs title consistency
check_filename_title_consistency() {
    print_status $BLUE "Checking filename vs title consistency..."
    
    local mismatched_count=0
    local total_files=0
    
    # Create output file
    > "$FILENAME_TITLE_ISSUES_FILE"
    echo "# Filename vs Title Consistency Issues" > "$FILENAME_TITLE_ISSUES_FILE"
    echo "# Generated on $(date)" >> "$FILENAME_TITLE_ISSUES_FILE"
    echo "" >> "$FILENAME_TITLE_ISSUES_FILE"
    
    # Check each .md file
    while read -r file; do
        local filename=$(basename "$file" .md)
        if [ "$filename" = "_Sidebar" ]; then
            continue  # Skip sidebar file
        fi
        
        total_files=$((total_files + 1))
        # # Check if filename follows convention: (module_type)-(panoply_*)
        # if ! echo "$filename" | grep -q "^[^-]*-panoply_"; then
        #     mismatched_count=$((mismatched_count + 1))
        #     echo "FILENAME CONVENTION VIOLATION: $filename.md doesn't follow 'module_type-panoply_*' pattern" | tee -a "$FILENAME_TITLE_ISSUES_FILE"
        #     echo "  Expected: 'module_type-panoply_*' (e.g., 'Data-Analysis-Modules-panoply_nmf')" >> "$FILENAME_TITLE_ISSUES_FILE"
        #     echo "  Found: '$filename'" >> "$FILENAME_TITLE_ISSUES_FILE"
        #     echo "" >> "$FILENAME_TITLE_ISSUES_FILE"
        #     continue
        # fi
        
        # Extract module name from filename (after the last dash)
        local module_name=$(echo "$filename" | sed 's/.*-//')
        
        # Check first line for title format: # ```(module_name)```
        local first_line=$(head -n 1 "$file")
        local expected_title="# \`\`\`$module_name\`\`\`"
        
        if [ "$first_line" != "$expected_title" ]; then
            mismatched_count=$((mismatched_count + 1))
            print_and_log $RED "TITLE FORMAT VIOLATION: $filename.md has incorrect title format" "$FILENAME_TITLE_ISSUES_FILE"
            echo "  Expected: '$expected_title'" >> "$FILENAME_TITLE_ISSUES_FILE"
            echo "  Found: '$first_line'" >> "$FILENAME_TITLE_ISSUES_FILE"
            echo "" >> "$FILENAME_TITLE_ISSUES_FILE"
        fi
    done <<< "$(find "$WIKI_DIR" -name "*.md" -type f)"
    
    if [[ "$mismatched_count" -gt 0 ]]; then COLOR=$YELLOW; else COLOR=$GREEN; fi
    print_status $COLOR "Filename vs title consistency check complete. Found $mismatched_count violations out of $total_files total."
    echo ""
    filename_title_issues=$mismatched_count # set globally to avoid return errors
    return 0
}

# Function to find the module type for a given module name
find_module_type() {
    local module_name=$1
    
    # Use find with regex pattern to match (.+):-${module_name}.md
    # This will return the full path, from which we extract the module type
    local found_file=$(find "$WIKI_DIR" -maxdepth 1 -name "*:-${module_name}.md" -type f | head -n 1)
    
    if [[ -n "$found_file" ]]; then
        # Extract the module type from the filename
        # Pattern: (module_type):-(module_name).md
        local filename=$(basename "$found_file" .md)
        echo "$filename" | sed 's/:-.*$//' # if found, return module-type
        return 0
    fi
    
    # If no exact match found, return empty string
    echo ""
    return 0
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


# Function to check tasks directory for missing modules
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
            # echo "Checking $task_name"
            
            # Only check directories that contain WDL files
            if contains_wdl "$task_dir"; then
                total_count=$((total_count + 1))
                
                # Check if this module exists in any module type category
                local found_module_type=$(find_module_type "$task_name")
                # echo "Found module type: $found_module_type"
                
                if (echo "$found_module_type" | grep -Eq "Report-Modules|Support-Modules|Data-Preparation-Modules|Data-Analysis-Modules"); then
                    echo "FOUND: $task_name ($found_module_type)"
                elif [[ "$found_module_type"=="" ]]; then # if not found
                    missing_count=$((missing_count + 1))
                    # Determine suggested module type based on minimal assumptions
                    print_and_log $RED "MISSING: $task_name" "$MISSING_TASKS_FILE"
                    echo "  Expected file: $WIKI_DIR/<MODULE_TYPE>:-${task_name}.md" >> "$MISSING_TASKS_FILE"
                    echo "  Note: Module type classification is based on minimal assumptions:" >> "$MISSING_TASKS_FILE"
                    echo "    - Report modules have '_report' suffix" >> "$MISSING_TASKS_FILE"
                    echo "    - Other modules are classified as Support, Data-Preparation, or Data-Analysis" >> "$MISSING_TASKS_FILE"
                    echo "" >> "$MISSING_TASKS_FILE"
                else # if miscategorized                    missing_count=$((missing_count + 1))
                    # Determine suggested module type based on minimal assumptions
                    print_and_log $RED "MISCATEGORIZED: $task_name (currently: $found_module_type)" "$MISSING_TASKS_FILE"
                    echo "  Expected file: $WIKI_DIR/<MODULE_TYPE>:-${task_name}.md" >> "$MISSING_TASKS_FILE"
                    echo "  Note: Module type classification is based on minimal assumptions:" >> "$MISSING_TASKS_FILE"
                    echo "    - Report modules have '_report' suffix" >> "$MISSING_TASKS_FILE"
                    echo "    - Other modules are classified as Support, Data-Preparation, or Data-Analysis" >> "$MISSING_TASKS_FILE"
                    echo "" >> "$MISSING_TASKS_FILE"
                fi
            else
                skipped_count=$((skipped_count + 1))
                echo "SKIPPED: $task_name (no WDL file found)"
            fi
        fi
    done
    
    if [[ "$missing_count" -gt 0 ]]; then COLOR=$YELLOW; else COLOR=$GREEN; fi
    print_status $COLOR "Tasks check complete. Found $missing_count missing modules out of $total_count total (skipped $skipped_count directories without WDL files)."
    echo ""
    missing_tasks=$missing_count # internally set global variable to avoid exit-code issues from set -e
    return 0
}

# Function to check workflows directory for missing pipelines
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
                
                # Check if this workflow exists in any workflow category
                local found_module_type=$(find_module_type "$workflow_name")
                
                if (echo "$found_module_type" | grep -Eq "Workflow|Pipelines"); then
                    echo "FOUND: $workflow_name ($found_module_type)"
                elif [[ "$found_module_type"=="" ]]; then # if not found
                    missing_count=$((missing_count + 1))
                    # Default to Pipelines as per your assumption
                    print_and_log $RED "MISSING: $workflow_name" "$MISSING_WORKFLOWS_FILE"
                    echo "  Expected file: $WIKI_DIR/<WF_TYPE>:-${workflow_name}.md" >> "$MISSING_WORKFLOWS_FILE"
                    echo "  Note: Workflows are typically classified as Pipelines or Workflows" >> "$MISSING_WORKFLOWS_FILE"
                    echo "" >> "$MISSING_WORKFLOWS_FILE"
                else # if miscategorized
                    missing_count=$((missing_count + 1))
                    # Default to Pipelines as per your assumption
                    print_and_log $RED "MISCATEGORIZED: $workflow_name (currently: $found_module_type)" "$MISSING_WORKFLOWS_FILE"
                    echo "  Expected file: $WIKI_DIR/<WF_TYPE>:-${workflow_name}.md" >> "$MISSING_WORKFLOWS_FILE"
                    echo "  Note: Workflows are typically classified as Pipelines or Workflows" >> "$MISSING_WORKFLOWS_FILE"
                    echo "" >> "$MISSING_WORKFLOWS_FILE"
                fi
            else
                skipped_count=$((skipped_count + 1))
                echo "SKIPPED: $workflow_name (no WDL file found)"
            fi
        fi
    done
    
    if [[ "$missing_count" -gt 0 ]]; then COLOR=$YELLOW; else COLOR=$GREEN; fi
    print_status $COLOR "Workflows check complete. Found $missing_count missing pipelines out of $total_count total (skipped $skipped_count directories without WDL files)."
    echo ""
    missing_workflows=$missing_count # internally set global variable to avoid exit-code issues from set -e
    return 0
}

# Function to generate summary report
generate_report() {
    local sidebar_issues=$1
    local reference_issues=$2
    local orphaned_files=$3
    local filename_title_issues=$4
    local missing_tasks=$5
    local missing_workflows=$6
    
    print_status $BLUE "Generating summary report..."
    
    > "$WIKI_FORMAT_REPORT"
    
    cat << EOF > "$WIKI_FORMAT_REPORT"
# PANOPLY Wiki Format Report
Generated on: $(date)

## Configuration
- Wiki directory: $WIKI_DIR

## Summary
- Sidebar consistency issues: $sidebar_issues
- Internal reference issues: $reference_issues
- Orphaned files: $orphaned_files
- Filename vs title consistency issues: $filename_title_issues
- Missing tasks: $missing_tasks
- Missing workflows: $missing_workflows
- Total issues: $((sidebar_issues + reference_issues + orphaned_files + filename_title_issues + missing_tasks + missing_workflows))

## Sidebar Issues
$(cat "$SIDEBAR_ISSUES_FILE" 2>/dev/null || echo "No sidebar issues found")

## Reference Issues
$(cat "$REFERENCE_ISSUES_FILE" 2>/dev/null || echo "No reference issues found")

## Orphaned Files
$(cat "$ORPHANED_FILES_FILE" 2>/dev/null || echo "No orphaned files found")

## Filename vs Title Consistency Issues
$(cat "$FILENAME_TITLE_ISSUES_FILE" 2>/dev/null || echo "No filename vs title consistency issues found")

## Missing Modules
$(cat "$MISSING_TASKS_FILE" 2>/dev/null || echo "No missing tasks found")

$(cat "$MISSING_WORKFLOWS_FILE" 2>/dev/null || echo "No missing workflows found")

## Recommendations
1. Fix all broken internal references
2. Add missing files to _Sidebar.md
3. Remove or fix references to non-existent files
4. Consider removing truly orphaned files
5. Ensure consistent naming conventions
6. Fix filename vs title mismatches (either rename files or update titles)
7. Create missing wiki pages for all identified modules
8. Update appropriate overview pages (Data-Analysis-Modules.md, Data-Preparation-Modules.md, etc.)
9. Update _Sidebar.md to include new modules

## Notes
- Files that are not referenced by any other file may be truly orphaned
- Internal references should point to existing files
- All modules should be properly listed in _Sidebar.md
- Filenames should match the content they describe
- Module type classification follows minimal assumptions, and may need manual verification:
  - Tasks are classified as Report, Support, Data-Preparation, or Data-Analysis Modules
  - Workflows are classified as Pipelines or Workflows
- Only directories containing .wdl files are checked for missing wiki pages; utility directories without WDL files (e.g. panoply_utils) are automatically skipped
EOF

    print_status $GREEN "Summary report generated: $WIKI_FORMAT_REPORT"
}

# Main execution
main() {
    print_status $BLUE "PANOPLY Wiki Maintenance and Validation Tool"
    print_status $BLUE "============================================="
    echo ""
    
    # Create output directory
    mkdir -p "$OUTPUT_DIR"
    
    print_status $GREEN "Wiki directory: $WIKI_DIR"
    echo ""
    
    # Check if _Sidebar.md exists
    if [[ ! -f "$WIKI_DIR/_Sidebar.md" ]]; then
        print_status $RED "ERROR: _Sidebar.md not found in wiki directory"
        exit 1
    fi
    
    # Run checks
    local sidebar_issues=0
    local reference_issues=0
    local orphaned_files=0
    local filename_title_issues=0
    local missing_tasks=0
    local missing_workflows=0
    
    # Run wiki format checks unless explicitly skipped
    if [[ "$SKIP_WIKI_FORMAT" != true ]]; then
        check_sidebar_consistency
        #sidebar_issues=$? # set internally by check_sidebar_consistency
        
        echo ""
        
        check_internal_references
        #reference_issues=$? # set internally by check_internal_references
        
        echo ""
        
        if [ "$CHECK_ORPHANED" = true ]; then
            find_orphaned_files
            #orphaned_files=$? # set internally by find_orphaned_files
            echo ""
        else
            print_status $YELLOW "Skipping orphaned files check (use -o flag to turn on)"
            orphaned_files=0
            echo ""
        fi
        
        check_filename_title_consistency
        #filename_title_issues=$? # set internally by check_filename_title_consistency
        
        echo ""
    else
        print_status $YELLOW "Skipping wiki format checks (-f flag)"
        sidebar_issues=0
        reference_issues=0
        orphaned_files=0
        filename_title_issues=0
        echo ""
    fi
    
    echo ""
    
    # Run missing module checks if PANOPLY directory is provided
    if [[ -n "$PANOPLY_DIR" && "$SKIP_MISSING" != true ]]; then
        print_status $BLUE "Checking for missing modules between wiki and hydrant directory..."
        
        TASKS_DIR="$PANOPLY_DIR/hydrant/tasks"
        WORKFLOWS_DIR="$PANOPLY_DIR/hydrant/workflows"
        
        if [[ ! -d "$TASKS_DIR" ]]; then
            print_status $RED "ERROR: Tasks directory not found: $TASKS_DIR"
            exit 1
        fi
        
        if [[ ! -d "$WORKFLOWS_DIR" ]]; then
            print_status $RED "ERROR: Workflows directory not found: $WORKFLOWS_DIR"
            exit 1
        fi
        
        check_tasks
        check_workflows
        
        echo ""
    elif [[ "$SKIP_MISSING" == true ]]; then
        print_status $YELLOW "Skipping missing module checks (-s flag)"
        missing_tasks=0
        missing_workflows=0
        echo ""
    else
        print_status $YELLOW "No PANOPLY directory specified, skipping missing module checks (use -p flag to specify PANOPLY directory)"
        missing_tasks=0
        missing_workflows=0
        echo ""
    fi
    
    # Generate summary
    generate_report $sidebar_issues $reference_issues $orphaned_files $filename_title_issues $missing_tasks $missing_workflows
    
    echo ""
    print_status $BLUE "Check complete! Review the generated files:"
    echo "  - $SIDEBAR_ISSUES_FILE"
    echo "  - $REFERENCE_ISSUES_FILE"
    if [ "$CHECK_ORPHANED" = true ]; then
        echo "  - $ORPHANED_FILES_FILE"
    fi
    echo "  - $FILENAME_TITLE_ISSUES_FILE"
    if [[ -n "$PANOPLY_DIR" && "$SKIP_MISSING" != true ]]; then
        echo "  - $MISSING_TASKS_FILE"
        echo "  - $MISSING_WORKFLOWS_FILE"
    fi
    echo "  - $WIKI_FORMAT_REPORT"
    
    if [[ $((sidebar_issues + reference_issues + orphaned_files + filename_title_issues + missing_tasks + missing_workflows)) -gt 0 ]]; then
        print_status $YELLOW "Found issues that need attention."
        exit 0
    else
        print_status $GREEN "All wiki maintenance checks passed!"
        exit 0
    fi
}

# Parse command line arguments
CHECK_MODULE=""
CHECK_ORPHANED=false
PANOPLY_DIR=""
SKIP_MISSING=false
SKIP_WIKI_FORMAT=false

while getopts "hvw:p:m:osf" opt; do
    case ${opt} in
        h)
            show_usage
            exit 0
            ;;
        v)
            set -x
            ;;
        w) WIKI_DIR="${OPTARG}";;
        p) PANOPLY_DIR="${OPTARG}";;
        m)
            CHECK_MODULE="${OPTARG}"
            ;;
        o)
            CHECK_ORPHANED=true
            ;;
        s)
            SKIP_MISSING=true
            ;;
        f)
            SKIP_WIKI_FORMAT=true
            ;;
        \?) 
            echo "Invalid Option -${OPTARG}" >&2
            show_usage
            exit 1
            ;;
    esac
done

shift $((OPTIND -1))

# check for wiki directory
if [ -z "${WIKI_DIR}" ]; then
    show_usage
    exit 1
fi
if [ -z "${WIKI_DIR}" ] || [ ! SKIP_MISSING & -z "${PANOPLY_DIR}" ]; then
    show_usage
    exit 1
fi

# check if wiki directory exists before running any checks
if [[ ! -d "$WIKI_DIR" ]]; then
    print_status $RED "ERROR: Wiki directory not found: $WIKI_DIR"
    exit 1
fi

# If checking a specific module, do that instead of full check
if [[ -n "$CHECK_MODULE" ]]; then
    find_module_references "$CHECK_MODULE"
    exit 0
fi

# Run main function
main "$@"
