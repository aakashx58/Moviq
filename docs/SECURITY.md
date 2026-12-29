# Security Policy

**Project:** Moviq

Everything moves with Moviq.  
**Version:** 1.0  
**Last Updated:** December 29, 2026

---

## Supported Versions

| Version | Supported | Notes |
|---------|-----------|-------|
| 1.0.x   | ✅ Yes    | Current stable release |

---

## Reporting a Vulnerability

If you discover a security vulnerability in Moviq, please report it responsibly:

1. **Do not** create a public GitHub issue for security vulnerabilities
2. Email the security team at: security@moviq.com
3. Include the following details:
   - Description of the vulnerability
   - Steps to reproduce
   - Affected version(s)
   - Potential impact
   - Suggested fix (if any)

We will acknowledge your report within **48 hours** and provide a resolution timeline within **7 days**.

> **Current implementation status (demo build):** Moviq currently runs entirely on in-memory demo data sources with no network calls, no tokens and no persisted credentials, so no secrets exist in the app. The production controls below (JWT + refresh rotation, `flutter_secure_storage`, HTTPS/certificate pinning, `.env` configuration) are required before connecting a real backend. Validators already enforce input rules on auth and shipment forms, and error messages shown to users never include stack traces.

---

## Security Practices

### Authentication & Authorization

- **Token-based auth:** JWT access tokens (short-lived) and refresh tokens (long-lived)
- **Secure storage:** Tokens stored using `flutter_secure_storage` (encrypted at rest, platform-native Keychain/Keystore)
- **No password storage:** Passwords are never stored locally on the device
- **Token refresh:** Automatic token refresh on 401 responses via Dio interceptor
- **Logout clears all data:** Secure storage cleared on logout

### Network Security

- **HTTPS only:** All API communication over HTTPS; no mixed content
- **Certificate pinning:** Enabled for production builds (future)
- **Request timeouts:** Configured timeouts to prevent hanging connections
- **No sensitive URLs in logs:** Request URLs sanitized in debug logs

### Data Protection

- **Encrypted local storage:** Sensitive data (tokens, session info) encrypted via flutter_secure_storage
- **Regular local storage:** Non-sensitive cached data via Hive/SharedPreferences (not encrypted)
- **Offline cache:** Cached API responses with expiration timestamps
- **No PII in logs:** Personally identifiable information excluded from all logs

### Code Security

- **Environment variables:** API keys and secrets in `.env` file (gitignored)
- **No secrets in source:** Hardcoded API keys prohibited
- **Dependency scanning:** Regular `flutter pub outdated` and vulnerability checks
- **Code obfuscation:** Enabled for release builds
- **Release signing:** All release builds signed with production keystore

### Secure Coding Guidelines

| Practice | Requirement |
|----------|-------------|
| Input validation | All user input validated on client and server |
| Error messages | No stack traces or internal details exposed to users |
| Logging | No sensitive data (tokens, passwords, PII) in logs |
| Print statements | Removed from production code |
| Catch blocks | Never empty; always handle or log errors |
| Memory | Tokens cleared from memory on logout |

---

## Security Checklist for PRs

- [ ] No API keys or secrets in source code
- [ ] .env file not committed
- [ ] All network calls use HTTPS
- [ ] Tokens stored in flutter_secure_storage
- [ ] No sensitive data logged
- [ ] Input validation implemented
- [ ] Error handling doesn't leak internals
- [ ] Dependencies up to date (no known vulnerabilities)

---

## Incident Response

1. **Triage:** Assess severity and impact within 24 hours
2. **Contain:** Disable affected features or deploy hotfix if needed
3. **Fix:** Develop and test the security patch
4. **Release:** Deploy patched version to app stores
5. **Notify:** Inform affected users if data was compromised
6. **Post-mortem:** Document lessons learned and preventive measures

---

## Contact

- **Security Email:** security@moviq.com
- **Response Time:** 48 hours (acknowledgment), 7 days (resolution timeline)
