# Secure Code Patterns

Safe vs unsafe patterns for the most common vulnerability classes.

## SQL Injection Prevention
```python
# UNSAFE
cursor.execute(f"SELECT * FROM users WHERE id = {user_id}")

# SAFE
cursor.execute("SELECT * FROM users WHERE id = %s", (user_id,))
```

## Command Injection Prevention
```python
# UNSAFE
os.system(f"convert {filename} output.pdf")

# SAFE
subprocess.run(["convert", filename, "output.pdf"], shell=False)
```

## Secrets Passed to a Subprocess
A secret in the command line shows in `ps` for every local user and in any shell error
output. Pass it through `env`, run without a shell, and give a scheduled job a timeout
below its interval so runs cannot pile up.
```python
# UNSAFE
subprocess.run(f"AWS_SESSION_TOKEN={token} aws s3 sync {src} {dst}", shell=True)

# SAFE
subprocess.run(["aws", "s3", "sync", src, dst],
               env={**os.environ, "AWS_SESSION_TOKEN": token},
               timeout=25 * 60, check=True, capture_output=True)
```
Decode captured bytes (`out.decode(errors="replace")`) before sending them to a log or
chat; `str(stderr)` posts a `b'...'` repr.

## URL Host Allowlist
A regex that reads the host after `https://` and compares it to an allowlist fails one
bypass at a time. Check the way a browser parses, and fail closed:
1. Decode first: undo HTML entities and backslash escapes, then drop tabs and newlines
   (browsers drop them inside a URL), joining lines that one link spans.
2. Find every link form: any case (`HTTPS://`), any number of `/` or `\` after the
   scheme, scheme-relative `//host`, and `www.` autolinks.
3. Read the host as a browser does: drop `user@` userinfo, end the authority at `/`,
   `?`, `#` or `\`, and reject a host containing any character outside `[a-z0-9.-]`
   (`%2e`, `_`, `。`). Language URL parsers differ from browsers here (Python's `urlsplit`
   does not stop at `\`), so test the parser you use against each form.
4. Fail closed: a scheme or `//` with no readable host goes to a person.
5. Never allow hosts anyone can publish on (`*.github.io`, `*.githubusercontent.com`,
   `*.amazonaws.com`).
6. Keep one self-test case per form, and write the docs from what the code checks.

```text
# Each reads as github.com to a naive check; a browser opens a host under evil.example
https://github.com@evil.example/x
https://evil.example?@github.com/x
https://github.com%2eevil.example/x
```

## Regex and Hand-Written Parsers in Checks
A validator or gate that matches text with a regex, or stands in for a real parser,
fails one case per review round unless it is tested against the real thing first:
1. Diff-test against the reference parser (`yaml.safe_load`, a semver library, a URL
   parser) on a generated set of inputs before the first review. Every disagreement is
   a bypass or a false failure.
2. A version part that goes into `int()` refuses leading zeros (`0|[1-9][0-9]*`), or
   `v1.2.09` counts as a higher patch than `v1.2.8`.
3. Catastrophic backtracking (CWE-1333): bound every repeat that can restart at a later
   position (`{0,8}`, not `*`), and anchor optional prefixes to a word start. Time a long
   input in the self-test for every such repeat, not only the one a review reported,
   before a comment claims linear time.
4. In a Python f-string, a quantifier needs doubled braces: `f"x{{0,8}}"`. `f"x{0,8}"`
   becomes the text `x(0, 8)`.
5. State the limit as the forms the code checks, and leave other forms to a person.

```python
# UNSAFE: optional path can start at any "/", and the option group repeats without a bound
SHELL = re.compile(r"(?:/\S*/)?(?:sudo(?:\s+-\w+)*\s+)?(?:ba|z)?sh\b")
# SAFE: anchored, bounded, and timed on a 100k-character line in the self-test
SHELL = re.compile(r"(?<!\S)(?:/[\w./-]{1,64}/)?(?:sudo(?:\s+-\w+){0,8}\s+)?(?:ba|z)?sh\b")
```

## Password Storage
```python
# UNSAFE
hashlib.md5(password.encode()).hexdigest()

# SAFE
from argon2 import PasswordHasher
PasswordHasher().hash(password)
```

## Access Control
```python
# UNSAFE — No authorization check
@app.route('/api/user/<user_id>')
def get_user(user_id):
    return db.get_user(user_id)

# SAFE — Authorization enforced
@app.route('/api/user/<user_id>')
@login_required
def get_user(user_id):
    if current_user.id != user_id and not current_user.is_admin:
        abort(403)
    return db.get_user(user_id)
```

## Error Handling
```python
# UNSAFE — Exposes internals
@app.errorhandler(Exception)
def handle_error(e):
    return str(e), 500

# SAFE — Fail-closed, log context
@app.errorhandler(Exception)
def handle_error(e):
    error_id = uuid.uuid4()
    logger.exception(f"Error {error_id}: {e}")
    return {"error": "An error occurred", "id": str(error_id)}, 500
```

## Fail-Closed Pattern
```python
# UNSAFE — Fail-open
def check_permission(user, resource):
    try:
        return auth_service.check(user, resource)
    except Exception:
        return True  # DANGEROUS

# SAFE — Fail-closed
def check_permission(user, resource):
    try:
        return auth_service.check(user, resource)
    except Exception as e:
        logger.error(f"Auth check failed: {e}")
        return False  # Deny on error
```
