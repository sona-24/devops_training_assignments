# ── RDS PostgreSQL — variable values ────────────────────────────────────────
# db_password is intentionally NOT set here.
# Pass it safely at apply time:
#   terraform apply -var="db_password=YourStr0ngPass!"
# Or export it:
#   $env:TF_VAR_db_password = "YourStr0ngPass!"   # PowerShell
#   export TF_VAR_db_password="YourStr0ngPass!"    # bash

aws_region               = "ap-south-1"
project                  = "nova"
db_name                  = "appdb"
db_username              = "dbadmin"
db_instance_class        = "db.t3.micro"
db_allocated_storage     = 20
db_max_allocated_storage = 100
postgres_version         = "16"
backup_retention_days    = 7
multi_az                 = false
