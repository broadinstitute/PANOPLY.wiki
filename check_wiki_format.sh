#!/bin/bash

# check_wiki_format.sh - Script to check PANOPLY wiki for format issues and inconsistencies
# 
# This script performs comprehensive validation of the wiki structure:
# 1. Checks that all modules appear in _Sidebar.md
# 2. Checks that all _Sidebar.md references exist as files
# 3. Checks that all internal references within module files exist
# 4. Lists all references TO a given module
# 5. Identifies orphaned files and broken links

set -e

# Output files
SIDEBAR_ISSUES_FILE="sidebar_issues.txt"
REFERENCE_ISSUES_FILE="reference_issues.txt"
ORPHANED_FILES_FILE="orphaned_files.txt"
WIKI_FORMAT_REPORT="wiki_format_report.txt"
FILENAME_TITLE_ISSUES_FILE="filename_title_issues.txt"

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

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS] [WIKI_DIR]"
    echo ""
    echo "Options:"
    echo "  -h, --help     Show this help message"
    echo "  -v, --verbose  Show detailed output"
    echo "  -q, --quiet    Suppress status messages"
    echo "  -m MODULE      Check references to specific module (e.g., -m panoply_nmf)"
    echo "  -o             Turn on orphaned files check (default is off)"
    echo ""
    echo "Arguments:"
    echo "  WIKI_DIR       Path to the PANOPLY wiki directory"
    echo ""
    echo "Examples:"
    echo "  $0                                    # Use default wiki path"
    echo "  $0 /path/to/wiki                     # Custom wiki path"
    echo "  $0 -m panoply_nmf                    # Check references to specific module"
    echo "  $0 -m panoply_nmf /path/to/wiki      # Both options"
    echo ""
    echo "This script checks for wiki format issues, missing references, and inconsistencies."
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
    echo "Found ${#wiki_files[@]} .md files in wiki"
    echo ""
    
    # Check for modules in sidebar that don't exist as files
    echo "Checking sidebar references..." >> "$SIDEBAR_ISSUES_FILE"
    for module in "${sidebar_modules[@]}"; do
        if [[ -n "$module" ]]; then
            local found=false # reset found variable
            
            fn=`ls $WIKI_DIR/$module`
            if [[ -n "$fn" ]]; then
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
    
    print_status $GREEN "Sidebar check complete. Found $missing_files missing files and $missing_from_sidebar files not in sidebar."
    sidebar_issues=$((missing_files + missing_from_sidebar))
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
    find "$WIKI_DIR" -name "*.md" -type f | while read -r file; do
        local filename=$(basename "$file")
        if [[ "$filename" == "_Sidebar.md" ]]; then
            continue  # Skip sidebar file
        fi
        
        # Extract all internal links from the file
        grep -o '\[[^]]*\]([^)]*)' "$file" | while read -r link; do
            local link_text=$(echo "$link" | sed 's/\[\([^]]*\)\].*/\1/')
            local link_target=$(echo "$link" | sed 's/.*(\([^)]*\))/\1/')
            
            # Remove .md extension if present
            link_target=$(echo "$link_target" | sed 's/\.md$//')
            
            # Check if target exists
            if [[ -n "$link_target" && "$link_target" != "#" ]]; then
                total_refs=$((total_refs + 1))
                
                # Check if target file exists
                local target_exists=false
                if [[ -f "$WIKI_DIR/${link_target}.md" ]]; then
                    target_exists=true
                elif [[ -f "$WIKI_DIR/${link_target}" ]]; then
                    target_exists=true
                fi
                
                if [[ "$target_exists" == false ]]; then
                    broken_refs=$((broken_refs + 1))
                    echo "BROKEN REFERENCE: In $filename, link '$link_text' points to '$link_target' which doesn't exist" >> "$REFERENCE_ISSUES_FILE"
                fi
            fi
        done
    done
    
    print_status $GREEN "Internal references check complete. Found $broken_refs broken references out of $total_refs total."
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
    find "$WIKI_DIR" -name "*.md" -type f | while read -r file; do
        local filename=$(basename "$file")
        if grep -q "$module_name" "$file"; then
            ref_count=$((ref_count + 1))
            echo "  $filename"
            
            # Show the specific lines with references
            grep -n "$module_name" "$file" | while read -r line; do
                echo "    Line $line"
            done
        fi
    done
    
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
    find "$WIKI_DIR" -name "*.md" -type f | while read -r file; do
        local filename=$(basename "$file" .md)
        if [[ "$filename" == "_Sidebar" ]]; then
            continue  # Skip sidebar file
        fi
        
        # Check if this file is referenced in any other file
        local referenced=false
        find "$WIKI_DIR" -name "*.md" -type f | while read -r other_file; do
            if [[ "$file" != "$other_file" ]]; then
                if grep -q "$filename" "$other_file"; then
                    referenced=true
                    break
                fi
            fi
        done
        
        if [[ "$referenced" == false ]]; then
            orphaned_count=$((orphaned_count + 1))
            echo "ORPHANED: $filename.md (not referenced by any other file)" | tee -a "$ORPHANED_FILES_FILE"
        fi
    done
    
    print_status $GREEN "Orphaned files check complete. Found $orphaned_count orphaned files."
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
    find "$WIKI_DIR" -name "*.md" -type f | while read -r file; do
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
            echo "TITLE FORMAT VIOLATION: $filename.md has incorrect title format" | tee -a "$FILENAME_TITLE_ISSUES_FILE"
            echo "  Expected: '$expected_title'" >> "$FILENAME_TITLE_ISSUES_FILE"
            echo "  Found: '$first_line'" >> "$FILENAME_TITLE_ISSUES_FILE"
            echo "" >> "$FILENAME_TITLE_ISSUES_FILE"
        fi
    done
    
    print_status $GREEN "Filename vs title consistency check complete. Found $mismatched_count violations out of $total_files total."
    filename_title_issues=$mismatched_count # set globally to avoid return errors
    return 0
}

# Function to generate summary report
generate_report() {
    local sidebar_issues=$1
    local reference_issues=$2
    local orphaned_files=$3
    local filename_title_issues=$4
    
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
- Total issues: $((sidebar_issues + reference_issues + orphaned_files + filename_title_issues))

## Sidebar Issues
$(cat "$SIDEBAR_ISSUES_FILE" 2>/dev/null || echo "No sidebar issues found")

## Reference Issues
$(cat "$REFERENCE_ISSUES_FILE" 2>/dev/null || echo "No reference issues found")

## Orphaned Files
$(cat "$ORPHANED_FILES_FILE" 2>/dev/null || echo "No orphaned files found")

## Filename vs Title Consistency Issues
$(cat "$FILENAME_TITLE_ISSUES_FILE" 2>/dev/null || echo "No filename vs title consistency issues found")

## Recommendations
1. Fix all broken internal references
2. Add missing files to _Sidebar.md
3. Remove or fix references to non-existent files
4. Consider removing truly orphaned files
5. Ensure consistent naming conventions
6. Fix filename vs title mismatches (either rename files or update titles)

## Notes
- Files that are not referenced by any other file may be truly orphaned
- Internal references should point to existing files
- All modules should be properly listed in _Sidebar.md
- Filenames should match the content they describe
EOF

    print_status $GREEN "Summary report generated: $WIKI_FORMAT_REPORT"
}

# Main execution
main() {
    print_status $BLUE "PANOPLY Wiki Format Checker"
    print_status $BLUE "==========================="
    echo ""
    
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
    
    # Generate summary
    generate_report $sidebar_issues $reference_issues $orphaned_files $filename_title_issues
    
    echo ""
    print_status $BLUE "Check complete! Review the generated files:"
    echo "  - $SIDEBAR_ISSUES_FILE"
    echo "  - $REFERENCE_ISSUES_FILE"
    echo "  - $ORPHANED_FILES_FILE"
    echo "  - $FILENAME_TITLE_ISSUES_FILE"
    echo "  - $WIKI_FORMAT_REPORT"
    
    if [[ $((sidebar_issues + reference_issues + orphaned_files + filename_title_issues)) -gt 0 ]]; then
        print_status $YELLOW "Found issues that need attention."
        exit 1
    else
        print_status $GREEN "All wiki format checks passed!"
        exit 0
    fi
}

# Parse command line arguments
CHECK_MODULE=""
CHECK_ORPHANED=false

while getopts "hvw:m:o" opt; do
    case ${opt} in
        w) WIKI_DIR="${OPTARG}";;
        h)
            show_usage
            exit 0
            ;;
        v)
            set -x
            ;;
        m)
            CHECK_MODULE="${OPTARG}"
            ;;
        o)
            CHECK_ORPHANED=true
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
