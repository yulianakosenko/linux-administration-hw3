# PostgreSQL application user

Terraform creates the RDS database and its master user (`dbadmin`). Create a
separate least-privilege application login before deploying Django. Connect
using the master credentials from a trusted workstation or a secure session:

```sql
CREATE ROLE django_app LOGIN;
GRANT CONNECT ON DATABASE django_db TO django_app;
\c django_db
GRANT USAGE, CREATE ON SCHEMA public TO django_app;
```

Set the password interactively in `psql` (do not put it in this file or Git):

```text
\password django_app
```

Use that password as `DB_PASSWORD` in the Kubernetes Secret
`django-app-secret`. The secret must also contain `DJANGO_SECRET_KEY`.
