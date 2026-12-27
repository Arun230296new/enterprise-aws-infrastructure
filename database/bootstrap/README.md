# Database Bootstrap

## Infrastructure

Terraform provisions one private Amazon RDS MySQL instance.

Configuration:

- Database engine: MySQL
- Initial database: enterprise_app
- Storage: 20 GB gp3
- Encryption: enabled
- Public access: disabled
- Multi-AZ: disabled
- Automated backup retention: 7 days
- Deletion protection: enabled

## Secrets Manager

Terraform creates these credential secrets:

- enterprise-three-tier/master/database
- enterprise-three-tier/dev/database
- enterprise-three-tier/qa/database
- enterprise-three-tier/prod/database

The master secret contains the RDS administrator credentials.

The environment secrets contain separate application usernames and passwords.

Terraform does not execute SQL against the database. The application
databases and application users must be initialized separately.

## Manual database initialization

After the RDS instance is available:

1. Connect from an authorized private network location.
2. Retrieve the master credentials securely from Secrets Manager.
3. Retrieve the dev, qa, and prod credentials securely.
4. Replace the password placeholders in 01-create-environments.sql.
5. Execute the SQL script using the master database account.
6. Do not commit populated SQL files or expose credentials in logs.

The SQL script creates:

- dev_db and dev_app_user
- qa_db and qa_app_user
- prod_db and prod_app_user

Each application user receives permissions only on its own database.

## Important security notes

- Never store actual passwords in Git.
- Protect Terraform state because it contains sensitive generated values.
- Use an encrypted, access-controlled remote Terraform state backend.
- Do not enable public RDS access for application connectivity.
- Keep database credentials in Secrets Manager and retrieve them through
  the approved workload identity integration.

## Snapshot behavior

RDS final snapshots use a unique identifier to avoid collisions when
a database is destroyed and recreated.