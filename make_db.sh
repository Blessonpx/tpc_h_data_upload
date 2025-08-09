source $HOME/.bpxconfig

mysql --host=$HOST --user=$USER --password=$PASSWORD  --verbose << EOF

CREATE DATABASE TPCH_10GB;

EOF
