# Development Diary — 2026-11-29

**Date:** 2026-11-29  
**Project:** FastAPI User Management  
**Focus:** Fixing public Post visibility and stabilizing Docker/Playwright  
**Record type:** Daily entry based on terminal output and GitHub commit

## 1. Goal

Fix the two failing tests related to public access to draft Posts. Also make sure the Docker image can install and run Playwright with Firefox.

## 2. Docker build issue

The Docker build first failed when Playwright tried to install Firefox:

    error while loading shared libraries: libatomic.so.1

The Dockerfile was updated to install the missing `libatomic1` package before installing Python dependencies and Playwright.

The next build completed successfully:

    docker compose build api

The API and PostgreSQL containers were then started. The API later reported a healthy status.

## 3. Fixing guest access to Posts

The expected behavior was:

- Guests can read Posts with status `published`.
- Guests cannot read Posts with status `draft`.
- Signed-in users keep the existing Post access behavior.

The following changes were made:

### 3.1 Optional authentication

`app/dependencies.py` now has an optional OAuth2 token dependency using `auto_error=False`.

A new `get_optional_current_user()` function returns:
- the authenticated User when a valid token is provided;
- `None` when no token is provided;
- an authentication error when an invalid token is provided.

The existing `get_current_user()` dependency remains available for routes that require login.

### 3.2 Post filtering

The Post Repository now accepts an optional `status` filter in:
- `get_all()`;
- `count()`;
- `get_by_id()`.

The Post Service passes this filter to the Repository.

The public Post list and Post detail routes use the optional current user:
- when the visitor is a guest, the route filters by `published`;
- when the visitor is signed in, the route keeps the previous behavior.

The list query and count query use the same filter. This keeps the pagination total consistent with the visible results.

## 4. Test results

The Post API test file was run first:

    docker compose exec api pytest tests/api/test_posts.py -v

Result:

    14 passed

Then the full test suite was run:

    docker compose exec api pytest -q

Result:

    85 passed, 1 warning

The warning was `PytestRemovedIn10Warning` about a session-scoped fixture defined as an instance method. It did not cause a test failure, but it should be cleaned up in a later maintenance task.

Python syntax compilation was also checked:

    docker compose exec api python -m compileall -q app

The command completed without reporting a syntax error.

## 5. GitHub commit

The changes were committed and pushed to the `main` branch.

    Commit: 879d557
    Message: fix: stabilize Docker and guest post visibility

The push output confirmed that `main` was updated on `origin`.

The commit included these five files:
- `Dockerfile`;
- `app/dependencies.py`;
- `app/repositories/post_repository.py`;
- `app/routers/post.py`;
- `app/services/post_service.py`.

Other local modifications were not included in this commit.

## 6. What was learned

- Optional authentication is useful when one route supports both guests and signed-in users.
- A guest visibility rule must be applied to both the list and detail endpoints.
- Pagination totals must use the same filters as the returned records.
- Docker build errors and application logic errors are different problems and need separate checks.
- A full test pass is useful evidence, but warnings should still be reviewed.

## 7. Current result and next steps

The two Post visibility tests now pass, and the full suite reports 85 passing tests.

Next:
1. Review the remaining uncommitted files before deciding whether to keep or discard them.
2. Fix the pytest fixture warning.
3. Update the Weekly Report and this diary index.
4. Continue testing only after checking the scope of the next change.

**Note:** The result `85 passed, 1 warning` is the observed result from the supplied terminal output. It should not be described as a warning-free test run.
