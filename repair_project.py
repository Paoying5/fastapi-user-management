#!/usr/bin/env python3
"""Safe, targeted repair for FastAPI User Management & Analytics Dashboard.

Repairs:
1) Public Post list/count/read only return published posts.
2) User analytics selects only the columns it needs, not the password column.
3) Post analytics handles an empty Post table and can include users with zero posts.
4) Adds regression tests for the fixes.

The script backs up edited files, refuses to overwrite local edits in target files,
never edits .env or Alembic migrations, never deletes Docker volumes, and never
commits or pushes changes.
"""
from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime
from pathlib import Path

REPO_FILES = [
    Path("app/repositories/post_repository.py"),
    Path("app/services/post_service.py"),
    Path("analytics/user_analysis.py"),
    Path("analytics/post_analysis.py"),
    Path("tests/api/test_posts.py"),
]
NEW_TEST = Path("tests/unit/test_analytics_helpers.py")


def run(cmd: list[str], root: Path, capture: bool = False):
    print("\n$ " + " ".join(cmd))
    return subprocess.run(
        cmd, cwd=root, text=True,
        stdout=subprocess.PIPE if capture else None,
        stderr=subprocess.STDOUT if capture else None,
        check=False,
    )


def method_block(source: str, name: str):
    # Hỗ trợ cả method trong class (4 spaces) và function cấp module.
    marker = f"    def {name}("
    indent = "    "
    start = source.find(marker)
    if start < 0:
        marker = f"def {name}("
        indent = ""
        start = source.find(marker)
    if start < 0:
        raise RuntimeError(f"Không tìm thấy hàm {name}.")
    next_start = source.find("\n" + indent + "def ", start + len(marker))
    end = next_start if next_start >= 0 else len(source)
    return source[:start], source[start:end], source[end:]


def update_method(source: str, name: str, updater):
    before, block, after = method_block(source, name)
    return before + updater(block) + after


def add_public_filter(block: str, old_sig: str, new_sig: str, marker: str):
    if old_sig in block:
        block = block.replace(old_sig, new_sig, 1)
    elif new_sig not in block:
        raise RuntimeError(
            "Cấu trúc PostRepository khác phiên bản đã kiểm tra; dừng để tránh sửa nhầm."
        )
    if "if published_only:" not in block:
        if marker not in block:
            raise RuntimeError("Không tìm thấy vị trí thêm bộ lọc published_only.")
        code = (
            "        if published_only:\n"
            "            statement = statement.where(\n"
            '                Post.status == "published"\n'
            "            )\n\n"
        )
        block = block.replace(marker, code + marker, 1)
    return block


def patch_repository(source: str) -> str:
    source = update_method(source, "get_all", lambda b: add_public_filter(
        b,
        '        search: str = "",\n    ) -> list[Post]:',
        '        search: str = "",\n        published_only: bool = False,\n    ) -> list[Post]:',
        "        if search:\n",
    ))
    source = update_method(source, "count", lambda b: add_public_filter(
        b,
        '        search: str = "",\n    ) -> int:',
        '        search: str = "",\n        published_only: bool = False,\n    ) -> int:',
        "        if search:\n",
    ))
    source = update_method(source, "get_by_id", lambda b: add_public_filter(
        b,
        "        post_id: int,\n    ) -> Post | None:",
        "        post_id: int,\n        published_only: bool = False,\n    ) -> Post | None:",
        "        return (\n",
    ))
    return source


def patch_service(source: str) -> str:
    def get_posts(block: str) -> str:
        if "published_only=True" in block:
            return block
        old = (
            "        posts = (\n"
            "            self.repository.get_all(\n"
            "                limit=limit,\n"
            "                offset=offset,\n"
            "                search=search,\n"
            "            )\n"
            "        )\n\n"
            "        total = (\n"
            "            self.repository.count(\n"
            "                search=search\n"
            "            )\n"
            "        )"
        )
        new = (
            "        posts = (\n"
            "            self.repository.get_all(\n"
            "                limit=limit,\n"
            "                offset=offset,\n"
            "                search=search,\n"
            "                published_only=True,\n"
            "            )\n"
            "        )\n\n"
            "        total = (\n"
            "            self.repository.count(\n"
            "                search=search,\n"
            "                published_only=True,\n"
            "            )\n"
            "        )"
        )
        if old not in block:
            raise RuntimeError("Không nhận diện được hàm PostService.get_posts.")
        return block.replace(old, new, 1)

    def get_post(block: str) -> str:
        if "published_only=True" in block:
            return block
        old = (
            "        post = self.repository.get_by_id(\n"
            "            post_id\n"
            "        )"
        )
        new = (
            "        post = self.repository.get_by_id(\n"
            "            post_id,\n"
            "            published_only=True,\n"
            "        )"
        )
        if old not in block:
            raise RuntimeError("Không nhận diện được hàm PostService.get_post.")
        return block.replace(old, new, 1)

    source = update_method(source, "get_posts", get_posts)
    return update_method(source, "get_post", get_post)


def patch_user_analytics(source: str) -> str:
    if ".mappings().all()" in source and "User.full_name," in source:
        return source
    old = (
        "    users = session.scalars(\n"
        "        select(User)\n"
        "    ).all()\n\n"
        "    data = [\n"
        "        {\n"
        '            "id": user.id,\n'
        '            "name": user.name,\n'
        '            "email": user.email,\n'
        '            "role": user.role,\n'
        '            "full_name": user.full_name,\n'
        "        }\n"
        "        for user in users\n"
        "    ]"
    )
    new = (
        "    rows = session.execute(\n"
        "        select(\n"
        "            User.id,\n"
        "            User.name,\n"
        "            User.email,\n"
        "            User.role,\n"
        "            User.full_name,\n"
        "        )\n"
        "    ).mappings().all()\n\n"
        "    data = [\n"
        "        dict(row)\n"
        "        for row in rows\n"
        "    ]"
    )
    if old not in source:
        raise RuntimeError("Không nhận diện được truy vấn trong analytics/user_analysis.py.")
    return source.replace(old, new, 1)


def patch_post_analytics(source: str) -> str:
    if "from sqlalchemy.orm import Session" not in source:
        source = source.replace(
            "from sqlalchemy import select\n",
            "from sqlalchemy import select\nfrom sqlalchemy.orm import Session\n",
            1,
        )

    old_df = (
        "def get_posts_dataframe(session):\n"
        "    posts = session.scalars(\n"
        "        select(Post)\n"
        "    ).all()\n\n"
        "    data = []\n\n"
        "    for post in posts:\n"
        "        data.append(\n"
        "            {\n"
        '                "id": post.id,\n'
        '                "title": post.title,\n'
        '                "content": post.content,\n'
        '                "user_id": post.user_id,\n'
        "            }\n"
        "        )\n\n"
        "    return pd.DataFrame(data)"
    )
    new_df = (
        "def get_posts_dataframe(\n"
        "    session: Session,\n"
        ") -> pd.DataFrame:\n"
        "    rows = session.execute(\n"
        "        select(\n"
        "            Post.id,\n"
        "            Post.title,\n"
        "            Post.content,\n"
        "            Post.user_id,\n"
        "        )\n"
        "    ).mappings().all()\n\n"
        "    return pd.DataFrame(\n"
        "        [dict(row) for row in rows],\n"
        '        columns=["id", "title", "content", "user_id"],\n'
        "    )"
    )
    if old_df in source:
        source = source.replace(old_df, new_df, 1)
    elif new_df not in source:
        raise RuntimeError("Không nhận diện được hàm get_posts_dataframe.")

    _, stats, _ = method_block(source, "calculate_post_statistics")
    if "total_users: int | None = None" not in stats:
        new_stats = '''def calculate_post_statistics(
    df: pd.DataFrame,
    total_users: int | None = None,
) -> dict[str, int | float]:
    """Calculate Post statistics; pass total_users to include users with zero posts."""
    if "user_id" not in df.columns:
        raise ValueError("DataFrame must contain a 'user_id' column")

    counts = df["user_id"].value_counts().to_numpy(dtype=int)

    if total_users is not None:
        if not isinstance(total_users, int) or total_users < 0:
            raise ValueError("total_users must be a non-negative integer")
        if total_users < len(counts):
            raise ValueError("total_users cannot be less than users with posts")
        zero_post_users = total_users - len(counts)
        if zero_post_users:
            counts = np.pad(counts, (0, zero_post_users), constant_values=0)

    if len(counts) == 0:
        return {
            "total_posts": 0,
            "average_posts_per_user": 0,
            "max_posts_by_one_user": 0,
            "min_posts_by_one_user": 0,
            "std": 0,
        }

    return {
        "total_posts": int(len(df)),
        "average_posts_per_user": float(np.mean(counts)),
        "max_posts_by_one_user": int(np.max(counts)),
        "min_posts_by_one_user": int(np.min(counts)),
        "std": float(np.std(counts)),
    }
'''
        source = update_method(
            source,
            "calculate_post_statistics",
            lambda _block: new_stats,
        )
    return source


def analytics_tests() -> str:
    return '''import pandas as pd
import pytest
from sqlalchemy import event

from analytics.post_analysis import (
    calculate_post_statistics,
    get_posts_dataframe,
    merge_users_posts,
    posts_per_user,
)
from analytics.user_analysis import get_users_dataframe
from app.models import User


def test_user_analytics_does_not_select_password(db_session):
    user = User(
        name="Analytics User",
        email="analytics@example.com",
        role="user",
        password="hashed-test-password",
        full_name="Analytics User",
    )
    db_session.add(user)
    db_session.commit()

    engine = db_session.get_bind()
    statements = []

    def capture_sql(connection, cursor, statement, parameters, context, executemany):
        if statement.lstrip().upper().startswith("SELECT"):
            statements.append(statement)

    event.listen(engine, "before_cursor_execute", capture_sql)
    try:
        df = get_users_dataframe(db_session)
    finally:
        event.remove(engine, "before_cursor_execute", capture_sql)

    assert len(df) == 1
    assert "password" not in df.columns
    assert statements
    assert "password" not in statements[-1].lower()


def test_empty_posts_dataframe_has_expected_columns(db_session):
    df = get_posts_dataframe(db_session)
    assert df.empty
    assert list(df.columns) == ["id", "title", "content", "user_id"]
    per_user = posts_per_user(df)
    assert per_user.empty
    assert list(per_user.columns) == ["user_id", "post_count"]


def test_empty_post_statistics_are_safe(db_session):
    result = calculate_post_statistics(
        get_posts_dataframe(db_session),
        total_users=3,
    )
    assert result == {
        "total_posts": 0,
        "average_posts_per_user": 0,
        "max_posts_by_one_user": 0,
        "min_posts_by_one_user": 0,
        "std": 0,
    }


def test_post_average_includes_users_without_posts():
    df = pd.DataFrame(
        [
            {"id": 1, "title": "A", "content": "A", "user_id": 10},
            {"id": 2, "title": "B", "content": "B", "user_id": 10},
            {"id": 3, "title": "C", "content": "C", "user_id": 20},
        ],
        columns=["id", "title", "content", "user_id"],
    )
    result = calculate_post_statistics(df, total_users=3)
    assert result["total_posts"] == 3
    assert result["average_posts_per_user"] == pytest.approx(1.0)
    assert result["max_posts_by_one_user"] == 2
    assert result["min_posts_by_one_user"] == 0
    assert result["std"] == pytest.approx(pd.Series([2, 1, 0]).std(ddof=0))


def test_merge_users_with_empty_posts_returns_zero_counts():
    users_df = pd.DataFrame([
        {"id": 1, "name": "User 1", "role": "user"},
        {"id": 2, "name": "User 2", "role": "user"},
    ])
    posts_df = pd.DataFrame(columns=["id", "title", "content", "user_id"])
    result = merge_users_posts(users_df, posts_df)
    assert result["post_count"].tolist() == [0, 0]
'''


def visibility_tests() -> str:
    return '''


def test_public_post_list_excludes_archived_and_counts_only_published(user_client):
    published = user_client.post("/posts/", json={
        "title": "Public Article", "content": "Public content", "status": "published",
    })
    archived = user_client.post("/posts/", json={
        "title": "Old Article", "content": "Archived content", "status": "archived",
    })
    assert published.status_code == 201
    assert archived.status_code == 201

    user_client.headers.pop("Authorization", None)
    response = user_client.get("/posts/")
    assert response.status_code == 200
    returned_ids = {post["id"] for post in response.json()}
    assert published.json()["id"] in returned_ids
    assert archived.json()["id"] not in returned_ids
    assert response.headers["X-Total-Count"] == "1"


def test_public_cannot_read_archived_post_by_id(user_client):
    archived = user_client.post("/posts/", json={
        "title": "Archived Article", "content": "Archived content", "status": "archived",
    })
    assert archived.status_code == 201
    post_id = archived.json()["id"]

    user_client.headers.pop("Authorization", None)
    response = user_client.get(f"/posts/{post_id}")
    assert response.status_code == 404


def test_owner_can_still_list_own_draft_posts(user_client):
    draft = user_client.post("/posts/", json={
        "title": "My Draft", "content": "Draft content", "status": "draft",
    })
    assert draft.status_code == 201
    response = user_client.get("/posts/me")
    assert response.status_code == 200
    returned_ids = {post["id"] for post in response.json()}
    assert draft.json()["id"] in returned_ids
'''


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Sửa các lỗi đã xác định và kiểm tra project FastAPI."
    )
    parser.add_argument(
        "--project-root",
        type=Path,
        default=Path(__file__).resolve().parent,
        help="Thư mục gốc project (mặc định là thư mục chứa script).",
    )
    parser.add_argument(
        "--skip-docker-tests",
        action="store_true",
        help="Không chạy pytest trong Docker.",
    )
    args = parser.parse_args()
    root = args.project_root.expanduser().resolve()
    print("=" * 65)
    print("FASTAPI USER MANAGEMENT - SAFE REPAIR")
    print(f"Project: {root}")
    print("=" * 65)

    try:
        for relative in REPO_FILES:
            if not (root / relative).is_file():
                raise RuntimeError(f"Thiếu file: {relative}")
        if not (root / "tests/unit").is_dir():
            raise RuntimeError("Không tìm thấy thư mục tests/unit.")

        repo = root / REPO_FILES[0]
        service = root / REPO_FILES[1]
        user_analytics = root / REPO_FILES[2]
        post_analytics = root / REPO_FILES[3]
        posts_test = root / REPO_FILES[4]
        analytics_test = root / NEW_TEST

        changes = {
            REPO_FILES[0]: patch_repository(repo.read_text(encoding="utf-8")),
            REPO_FILES[1]: patch_service(service.read_text(encoding="utf-8")),
            REPO_FILES[2]: patch_user_analytics(user_analytics.read_text(encoding="utf-8")),
            REPO_FILES[3]: patch_post_analytics(post_analytics.read_text(encoding="utf-8")),
        }

        current_posts_tests = posts_test.read_text(encoding="utf-8")
        visibility_names = [
            "test_public_post_list_excludes_archived_and_counts_only_published",
            "test_public_cannot_read_archived_post_by_id",
            "test_owner_can_still_list_own_draft_posts",
        ]
        present = [f"def {name}(" in current_posts_tests for name in visibility_names]
        if any(present) and not all(present):
            raise RuntimeError(
                "File tests/api/test_posts.py có một phần test mới. "
                "Script dừng để tránh tạo hàm test trùng."
            )
        if not all(present):
            changes[REPO_FILES[4]] = current_posts_tests.rstrip() + visibility_tests() + "\n"

        if analytics_test.exists():
            existing = analytics_test.read_text(encoding="utf-8")
            expected = [
                "test_user_analytics_does_not_select_password",
                "test_empty_posts_dataframe_has_expected_columns",
                "test_empty_post_statistics_are_safe",
                "test_post_average_includes_users_without_posts",
                "test_merge_users_with_empty_posts_returns_zero_counts",
            ]
            if not all(f"def {name}(" in existing for name in expected):
                raise RuntimeError(
                    f"{NEW_TEST} đã tồn tại nhưng không giống file test dự kiến; không ghi đè."
                )
        else:
            changes[NEW_TEST] = analytics_tests()

        changed = [
            rel for rel, content in changes.items()
            if not (root / rel).exists()
            or (root / rel).read_text(encoding="utf-8") != content
        ]

        if changed:
            status = run(
                ["git", "status", "--porcelain", "--", *[str(p) for p in changed]],
                root,
                capture=True,
            )
            if status.returncode == 0 and (status.stdout or "").strip():
                raise RuntimeError(
                    "Các file cần sửa đang có thay đổi chưa commit. "
                    "Hãy commit hoặc sao lưu trước để tránh ghi đè.\n"
                    + status.stdout
                )

            backup_dir = (
                Path(tempfile.gettempdir())
                / "fastapi_user_management_backups"
                / datetime.now().strftime("%Y%m%d_%H%M%S")
            )
            backup_dir.mkdir(parents=True, exist_ok=True)
            for rel in changed:
                source = root / rel
                if source.exists():
                    target = backup_dir / rel
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(source, target)

            print(f"\n[BACKUP] Đã sao lưu file cũ tại: {backup_dir}")
            for rel in changed:
                target = root / rel
                target.parent.mkdir(parents=True, exist_ok=True)
                temporary = target.with_suffix(target.suffix + ".repair_tmp")
                temporary.write_text(changes[rel], encoding="utf-8")
                temporary.replace(target)
                print(f"[UPDATED] {rel}")
        else:
            print("\n[INFO] Các sửa đổi đã có sẵn; không ghi đè file.")

        syntax = run(
            [sys.executable, "-m", "compileall", "-q", "app", "analytics", "tests"],
            root,
        )
        if syntax.returncode != 0:
            print("[ERROR] Kiểm tra cú pháp Python không đạt.")
            return 1

        diff = run(["git", "diff", "--check"], root)
        if diff.returncode != 0:
            print("[WARNING] Git phát hiện lỗi khoảng trắng; hãy kiểm tra git diff.")
            return 1

        if args.skip_docker_tests:
            print("\n[WARNING] Đã bỏ qua pytest trong Docker; chưa xác nhận project chạy đúng.")
            return 0

        version = run(["docker", "compose", "version"], root, capture=True)
        if version.returncode != 0:
            print("\n[WARNING] Không dùng được Docker Compose. Hãy chạy pytest thủ công sau.")
            return 0

        ps = run(
            ["docker", "compose", "ps", "--status", "running", "--services"],
            root,
            capture=True,
        )
        running = set((ps.stdout or "").split()) if ps.returncode == 0 else set()
        if not {"api", "postgres"}.issubset(running):
            print("\n[WARNING] Chưa thấy cả api và postgres đang chạy.")
            print("Chạy: docker compose up -d postgres api")
            print("Sau đó chạy lại script để kiểm thử.")
            return 0

        focused = run(
            [
                "docker", "compose", "exec", "-T", "-e", "PYTHONPATH=/app",
                "api", "pytest", "-q",
                "tests/api/test_posts.py",
                "tests/unit/test_analytics_helpers.py",
            ],
            root,
        )
        if focused.returncode != 0:
            print("\n[ERROR] Test tập trung chưa đạt. Hãy xem lỗi ở trên; chưa nên commit.")
            return 2

        print("\n[PASS] Test tập trung đã đạt. Đang chạy toàn bộ test suite...")
        full = run(
            [
                "docker", "compose", "exec", "-T", "-e", "PYTHONPATH=/app",
                "api", "pytest", "-q",
            ],
            root,
        )
        if full.returncode != 0:
            print(
                "\n[WARNING] Test tập trung đạt nhưng toàn bộ suite còn lỗi. "
                "Giữ lại bản sửa để kiểm tra tiếp; chưa commit/push."
            )
            return 1

        print("\n[SUCCESS] Toàn bộ test suite đã chạy thành công.")
        print("Kiểm tra git diff rồi mới commit các thay đổi.")
        return 0

    except Exception as exc:
        print(f"\n[ERROR] {exc}")
        print("Script đã dừng để tránh sửa nhầm file.")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
