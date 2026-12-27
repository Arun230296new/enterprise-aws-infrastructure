-- Enterprise Three-Tier Application
-- Run this script against the RDS MySQL instance using the database administrator.
-- Replace each {{..._PASSWORD}} placeholder with the matching password
-- from Secrets Manager before execution. Do not commit populated passwords.

CREATE DATABASE IF NOT EXISTS dev_db;
CREATE DATABASE IF NOT EXISTS qa_db;
CREATE DATABASE IF NOT EXISTS prod_db;

CREATE USER IF NOT EXISTS 'dev_app_user'@'%' IDENTIFIED BY '{{DEV_PASSWORD}}';
CREATE USER IF NOT EXISTS 'qa_app_user'@'%' IDENTIFIED BY '{{QA_PASSWORD}}';
CREATE USER IF NOT EXISTS 'prod_app_user'@'%' IDENTIFIED BY '{{PROD_PASSWORD}}';

GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX
ON dev_db.* TO 'dev_app_user'@'%';

GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX
ON qa_db.* TO 'qa_app_user'@'%';

GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX
ON prod_db.* TO 'prod_app_user'@'%';

FLUSH PRIVILEGES;
