source $HOME/.bpxconfig

check_file_exists() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        echo "Error: File '$file' not found."
        exit 1
    fi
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



table_source="$1"

if [[ "$table_source" == "nation" ]]; then
	check_file_exists "$HOME/queries/nation.sql"
	execute_sql_file "$HOME/queries/nation.sql"
elif [[ "$table_source" == "region" ]]; then
        check_file_exists "$HOME/queries/region.sql"
        execute_sql_file "$HOME/queries/region.sql"
elif [[ "$table_source" == "supplier" ]]; then
        check_file_exists "$HOME/queries/supplier.sql"
        execute_sql_file "$HOME/queries/supplier.sql"
elif [[ "$table_source" == "partsupp" ]]; then
        check_file_exists "$HOME/queries/partsupp.sql"
        execute_sql_file "$HOME/queries/partsupp.sql"
elif [[ "$table_source" == "part" ]]; then
        check_file_exists "$HOME/queries/part.sql"
        execute_sql_file "$HOME/queries/part.sql"
elif [[ "$table_source" == "orders" ]]; then
        check_file_exists "$HOME/queries/orders.sql"
        execute_sql_file "$HOME/queries/orders.sql"
elif [[ "$table_source" == "lineitem" ]]; then
        check_file_exists "$HOME/queries/lineitem.sql"
        execute_sql_file "$HOME/queries/lineitem.sql"
else
    echo "Invalid table input. Should be among the following: nation,region,supplier,partsupp "
fi




#mysql --host=$HOST --user=$USER --password=$PASSWORD  --verbose << EOF

#CREATE DATABASE TPCH_10GB;

#EOF
