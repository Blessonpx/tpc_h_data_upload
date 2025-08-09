# Upload template for TPCH Data generated
Primarily based on shell scripts for uploading data to MySQL tables 
## split_files.sh
Script used to divide a given large CSV file into batches of a specified batch size. 
The division can happen for a file with or without headers. 
INPUTS:
input_filename="$1"
batchsize="$2"
header_present="$3"

## create_tables.sh
Creates MySQL tables for tables like nation, region, line_item, and customers, etc. 
First, checks if the SQL table file is present, then execute; else exits. 

## make_db.sh
Creates the DB in MySQL 

## upload_files.sh
Uploads data into the MySQL tables based on the number of files that are present in batches under the data folder. 

