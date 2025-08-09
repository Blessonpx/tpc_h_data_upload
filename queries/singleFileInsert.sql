SET unique_checks = 0;
SET foreign_key_checks = 0;
SET autocommit=0;

START TRANSACTION;
LOAD DATA LOCAL INFILE '$file' INTO TABLE ${table}
FIELDS TERMINATED BY '|' 
LINES TERMINATED BY '\n'

;
COMMIT;



SET unique_checks = 1;
SET foreign_key_checks = 1;
SET autocommit=1;


