# Security

wtree is designed with security as a priority.

## Built-in Security Features

- **Input Validation**: All branch names are validated using `git check-ref-format` to prevent injection attacks
- **Safe Command Execution**: Hook commands run in isolated subshells, not through `eval`
- **Checksum Verification**: Updates verify SHA256 checksums before installation
- **Secure Downloads**: Updates download from tagged releases, not the main branch
- **No Arbitrary Code Execution**: Hook system prevents command injection vulnerabilities

## Best Practices

### For `.wtreerc` Hook Security

- Only commit `.wtreerc` files from trusted sources
- Review hook commands before running `wtree new`
- Use `--skip-hooks` flag if you need to bypass hooks temporarily
- Keep hooks simple and auditable

### For Updates

- The update system verifies checksums automatically
- If checksum verification fails, the update is aborted
- Always update from official releases when possible

## Update Security Details

When you run `wtree update`, the following security measures are in place:

1. **Tagged Release Downloads**: Downloads from GitHub releases (e.g., `v1.0.0`) instead of the main branch
2. **SHA256 Checksum Verification**:
   - Downloads checksum file (`wtree.sha256`) from the release
   - Computes actual checksum of downloaded file
   - Aborts if checksums don't match
3. **Graceful Fallback**: If release/checksum unavailable, falls back to main branch with warnings
4. **Atomic Replacement**: Uses temporary files and atomic move operations

## Reporting Security Issues

If you discover a security vulnerability, please email security@commerce-wave.com instead of using public issue tracker.

We take all security reports seriously and will respond promptly.
