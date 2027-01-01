import pytest
from django.core.management import call_command


@pytest.mark.django_db
def test_no_missing_migrations():
    """模型有变更但未生成迁移时，makemigrations 会抛出 SystemExit 让 CI 失败"""
    call_command("makemigrations", check_changes=True, dry_run=True, verbosity=0)
