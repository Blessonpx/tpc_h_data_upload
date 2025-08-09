source $HOME/.bpxconfig

check_file_exists() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        echo "Error: File '$file' not found."
        exit 1
    fi
}



check_file_exists_like() {
    local pattern="$1"
    shopt -s nullglob       # Enable nullglob to avoid literal pattern if no match
    local files=( $pattern )  # Expand the pattern into an array

    if [[ ${#files[@]} -eq 0 ]]; then
        echo "Error: No files matching '$pattern' found."
        exit 1
    else
        echo "Found  file(s): of pattern ${pattern}"
    fi
    shopt -u nullglob       # Restore default behavior
}


execute_sql_file() {
    local filename="$1"

    if [[ ! -f "$filename" ]]; then
        echo "Error: SQL file '$filename' not found."
        return 1
    fi
    echo "Executing sql file $filename .... "
    mysql --host="$HOST" --database="$DB" --user="$USER" --password="$PASSWORD" --verbose <<EOF
SOURCE $filename;
EOF
}

execute_sql_singleFileInsert() {
    local sqlfilename="$1"
    local csvFileName="$2"
    local tableName="$3"

    if [[ ! -f "$sqlfilename" ]]; then
        echo "Error: SQL file '$sqlfilename' not found."
        return 1
    fi

    if [[ ! -f "$csvFileName" ]]; then
        echo "Error: SQL file '$csvFileName' not found."
        return 1
    fi

    # Export variables for envsubst
    export file="$csvFileName"
    export table="$tableName"

    # Substitute variables and pipe to mysql
    envsubst < "$sqlfilename" | mysql --host="$HOST" --database="$DB" --user="$USER" --password="$PASSWORD" --local-infile=1 "$DB"
}





execute_sql_multiFileInsert() {
    local sqlFileName="${1}"
    local pattern="${2}"
    local tableName="${3}"
    #local pattern="$1"
    shopt -s nullglob       # Enable nullglob to avoid literal pattern if no match
    local files=( $pattern )  # Expand the pattern into an array

    export table="$tableName"

    if [[ ${#files[@]} -eq 0 ]]; then
        echo "Error: No files matching '$pattern' found."
        exit 1
    else
        echo "Found ${#files[@]} file(s):"
	execute_sql_file "$HOME/queries/startTransaction.sql"
        for f in "${files[@]}"; do
            echo "executing ....  $f"
	    export file="$f"
	    envsubst < "$sqlFileName" | mysql --host="$HOST" --database="$DB" --user="$USER" --password="$PASSWORD" --local-infile=1 "$DB"
	    #execute_sql_file "$HOME/queries/multiFileInsert.sql"
        done
	execute_sql_file "$HOME/queries/endTransaction.sql"
    fi
    shopt -u nullglob       # Restore default behavior
}


table_source="$1"

if [[ "$table_source" == "nation" ]]; then
	check_file_exists "$HOME/data/nation.csv"
	check_file_exists "$HOME/queries/singleFileInsert.sql"
	execute_sql_singleFileInsert "$HOME/queries/singleFileInsert.sql" "$HOME/data/nation.csv" "NATION"
elif [[ "$table_source" == "region" ]]; then
        check_file_exists "$HOME/data/region.csv"
        check_file_exists "$HOME/queries/singleFileInsert.sql"
        execute_sql_singleFileInsert "$HOME/queries/singleFileInsert.sql" "$HOME/data/region.csv" "REGION"
elif [[ "$table_source" == "supplier" ]]; then
        check_file_exists_like "$HOME/data/supplier_part*.csv"
        check_file_exists "$HOME/queries/multiFileInsert.sql"
        execute_sql_multiFileInsert "$HOME/queries/multiFileInsert.sql" "$HOME/data/supplier_part*.csv" "SUPPLIER"
elif [[ "$table_source" == "partsupp" ]]; then
        check_file_exists_like "$HOME/data/partsupp_part*.csv"
        check_file_exists "$HOME/queries/multiFileInsert.sql"
        execute_sql_multiFileInsert "$HOME/queries/multiFileInsert.sql" "$HOME/data/partsupp_part*.csv" "PARTSUPP"
elif [[ "$table_source" == "part" ]]; then
        check_file_exists_like "$HOME/data/part_part*.csv"
        check_file_exists "$HOME/queries/multiFileInsert.sql"
        execute_sql_multiFileInsert "$HOME/queries/multiFileInsert.sql" "$HOME/data/part_part*.csv" "PART"
elif [[ "$table_source" == "orders" ]]; then
        check_file_exists_like "$HOME/data/orders_part*.csv"
        check_file_exists "$HOME/queries/multiFileInsert.sql"
        execute_sql_multiFileInsert "$HOME/queries/multiFileInsert.sql" "$HOME/data/orders_part*.csv" "ORDERS"
elif [[ "$table_source" == "lineitem" ]]; then
        check_file_exists_like "$HOME/data/lineitem_part*.csv"
        check_file_exists "$HOME/queries/multiFileInsert.sql"
        execute_sql_multiFileInsert "$HOME/queries/multiFileInsert.sql" "$HOME/data/lineitem_part*.csv" "LINEITEM"
else
    echo "Invalid table input. Should be among the following: nation "
fi




#mysql --host=$HOST --user=$USER --password=$PASSWORD  --verbose << EOF

#CREATE DATABASE TPCH_10GB;

#EOF
