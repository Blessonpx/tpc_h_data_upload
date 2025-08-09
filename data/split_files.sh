#!/bin/bash

# Input parameters
input_filename="$1"
batchsize="$2"
header_present="$3"

# Validate input
if [[ ! -f "$input_filename" ]]; then
    echo "Error: File '$input_filename' not found."
    exit 1
fi

if ! [[ "$batchsize" =~ ^[0-9]+$ ]]; then
    echo "Error: Batch size must be a positive integer."
    exit 1
fi

# Variables
filename_prefix=$(basename "$input_filename" .csv)
output_dir="split_output"
mkdir -p "$output_dir"

# If header is present, store it and remove it from content
if [[ "$header_present" == "true" ]]; then
    header=$(head -n 1 "$input_filename")
    tail -n +2 "$input_filename" > "$output_dir/temp_file_body.csv"
    data_file="$output_dir/temp_file_body.csv"
else
    data_file="$input_filename"
fi

# Split the file
split -l "$batchsize" -d --additional-suffix=.csv "$data_file" "$output_dir/${filename_prefix}_part_"

# Re-add header to each split file (if required)
if [[ "$header_present" == "true" ]]; then
    for file in "$output_dir"/${filename_prefix}_part_*.csv; do
        tmpfile="${file}.tmp"
        echo "$header" > "$tmpfile"
        cat "$file" >> "$tmpfile"
        mv "$tmpfile" "$file"
    done
    # Cleanup temp file
    rm -f "$data_file"
fi


mv $output_dir/*.csv .
rm $input_filename 
echo "File successfully split into chunks of $batchsize lines in $output_dir/"

