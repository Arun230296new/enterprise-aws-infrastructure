# Database Bootstrap

Terraform creates one private Amazon RDS MySQL instance and stores credentials
in AWS Secrets Manager.

The initial RDS database is `enterprise_app`.

After the RDS instance is available:

1. Retrieve the `master` secret from Secrets Manager using an authorized operator.
2. Retrieve the `dev`, `qa`, and `prod` secrets securely.
3. Replace the password placeholders in `01-create-environments.sql` with the
   corresponding application passwords.
4. Connect to the RDS endpoint from an authorized private network location.
5. Execute the SQL bootstrap script.
6. Do not commit the populated SQL file or expose credentials in terminal logs.

The script creates three databases and separate application users. Each
application user receives permissions only on its own environment database.
