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
