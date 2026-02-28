---
name: security-check
description: Runs a security review on recently changed files. Checks for OWASP Top 10 vulnerabilities, LGPD compliance, hardcoded secrets, injection flaws, and healthcare data protection. Use before merging or pushing.
argument-hint: "[file or directory to check]"
---

## Security Check

Target: **${0:-recently changed files}**

Files to review: !`git diff origin/master...HEAD --name-only | grep -E '\.(ts|tsx|js|jsx)$'`

Run the security audit directly in Codex.
Use `../../references/agents/security-reviewer.md` as the detailed checklist.

Review scope:
- All files changed in the current branch (if no argument provided)
- The specific file/directory if $ARGUMENTS is provided

Checklist:
- Express/TypeScript: TypeORM injection, eval, path traversal, hardcoded secrets, JWT validation
- Next.js/React: XSS via dangerouslySetInnerHTML, sensitive data exposure, client-side data leaks
- LGPD: Clinical data encryption, audit trail, access control, patient data protection
- RBAC: Role enforcement, vinculo obrigatorio, multi-tenant isolation
- CORS: Proper origin configuration, no wildcards in production

Return verdict: SECURE | FIX REQUIRED (with specific line-level findings)
