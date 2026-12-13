# The PlanetScale Postgres of the apps. One database and one role for each
# app. To add an app, add one entry to local.apps. Do not write a new resource
# block.
locals {
  # The slugs from the PlanetScale dashboard.
  organization = "calebnbrown2004"
  database     = "asphodel"
  branch       = "main"
  host         = "us-east-5.pg.psdb.cloud"

  # One entry for each app. The key is the name of the database and of the
  # role.
  apps = {}
}

resource "planetscale_postgres_branch" "main" {
  organization       = local.organization
  database           = local.database
  name               = local.branch
  deletion_protected = true
  delete_descendants = false

  lifecycle {
    prevent_destroy = true
  }
}

# The role of OpenTofu. The postgresql provider uses it to make the databases.
resource "planetscale_postgres_branch_role" "tofu" {
  organization    = local.organization
  database        = local.database
  branch          = planetscale_postgres_branch.main.name
  name            = "tofu"
  inherited_roles = ["postgres"]

  lifecycle {
    prevent_destroy = true
  }
}

# The role of each app. The password is in the state only after the create.
# Copy it to the SOPS file of the app, then the app uses it.
resource "planetscale_postgres_branch_role" "app" {
  for_each = local.apps

  organization = local.organization
  database     = local.database
  branch       = planetscale_postgres_branch.main.name
  name         = each.key

  lifecycle {
    prevent_destroy = true
  }
}

# The role of OpenTofu owns each database. It cannot give the database to the
# app role: pscale_admin makes that role, so OpenTofu has no ADMIN on it. The
# grants below let the app make its own schemas and tables, and own them.
resource "postgresql_database" "app" {
  for_each = local.apps

  name = each.key
  # A database of PlanetScale can have connections from other roles. A drop
  # by mistake loses the data of an app.
  lifecycle {
    prevent_destroy = true
  }
}

# Each app connects to its own database only.
resource "postgresql_grant" "app_connect" {
  for_each = local.apps

  database    = postgresql_database.app[each.key].name
  role        = "public"
  object_type = "database"
  privileges  = []
}

resource "postgresql_grant" "app_database" {
  for_each = local.apps

  database    = postgresql_database.app[each.key].name
  role        = planetscale_postgres_branch_role.app[each.key].base_username
  object_type = "database"
  privileges  = ["CONNECT", "CREATE", "TEMPORARY"]
}

# PostgreSQL 15 and later give CREATE on public to the owner of the database
# only.
resource "postgresql_grant" "app_schema" {
  for_each = local.apps

  database    = postgresql_database.app[each.key].name
  schema      = "public"
  role        = planetscale_postgres_branch_role.app[each.key].base_username
  object_type = "schema"
  privileges  = ["CREATE", "USAGE"]
}

# The user name of a role has the routing suffix of the branch. libpq and the
# Node.js drivers read sslmode=verify-full from the URL.
output "app_database_urls" {
  description = "The DATABASE_URL of each app. Run: tofu output -json app_database_urls"
  value = {
    for name, role in planetscale_postgres_branch_role.app :
    name => "postgres://${role.username}:${urlencode(role.password)}@${local.host}:5432/${postgresql_database.app[name].name}?sslmode=verify-full"
  }
  sensitive = true
}
