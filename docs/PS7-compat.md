# PowerShell 7 Compatibility Checklist

This checklist is focused on **PowerShell 7+ (`pwsh`)** compatibility for this module, with emphasis on web requests, authentication, encoding, filesystem paths, and cross-platform behavior.

## Scope and baseline

- [x] Module manifest targets PowerShell 7+ (`PowerShellVersion = '7.0'`).
- [x] Module manifest declares Core edition compatibility (`CompatiblePSEditions = @('Core')`).
- [x] README documents PowerShell 7+ support on Windows, Linux, and macOS.

---

## 1) Web requests (HTTP behavior in PS7)

### Checklist

- [x] Use `Invoke-WebRequest` / `Invoke-RestMethod` without `-UseBasicParsing` (not needed in PS7).
- [x] Pass request metadata via hashtables (`@params`) for consistent behavior.
- [x] Set explicit `ContentType` for JSON and form-urlencoded payloads.
- [x] Build URI from configured API base URL plus API path.
- [x] Handle HTTP/transient failures (429/403/504) with retry/sleep logic.
- [x] Return response content in a consistent format (`Content` or UTF-8 stream fallback).
- [ ] Consider adding request timeout parameters (`-TimeoutSec`) for long-running/network-variable environments.
- [ ] Consider adding explicit `Accept = 'application/json'` headers for stricter API negotiation.

### Notes for this module

- API calls are centralized in `New-ApiRequest`, which uses `Invoke-WebRequest` and retry handling for common transient statuses.
- OAuth token acquisition is centralized in `New-ApiAccessToken` using `Invoke-RestMethod`.

---

## 2) Authentication and secret handling

### Checklist

- [x] Support `PSCredential` input for auth flows.
- [x] Avoid plaintext secrets in persistent files or module-level constants.
- [x] Convert provided secrets to `SecureString` where a credential object is required.
- [x] Use OAuth bearer tokens for API requests (`Authorization: Bearer ...`).
- [x] Keep tokens in module scope (script scope), not global scope.
- [ ] Consider token refresh/expiration handling if long sessions are expected.
- [ ] Consider replacing `Write-Host` auth error output with `Write-Error` for better automation semantics.

### Notes for this module

- `Set-DrmmApiParameters` supports either `Key` + `SecretKey` or a `Credential` parameter set.
- `New-ApiAccessToken` obtains and returns `access_token`, which is stored in `$script:ApiAccessToken`.

---

## 3) Encoding and content serialization

### Checklist

- [x] Encode outbound JSON request bodies as UTF-8 bytes before sending.
- [x] Decode stream responses explicitly as UTF-8 when needed.
- [x] Use `ConvertTo-Json` / `ConvertFrom-Json` consistently around REST boundaries.
- [x] Ensure non-ASCII characters are handled in request/response payloads.
- [ ] Consider documenting expected JSON depth in places that serialize nested objects.
- [ ] Consider normalizing error output encoding for logs in non-interactive hosts.

### Notes for this module

- `New-ApiRequest` uses `[System.Text.Encoding]::UTF8.GetBytes(...)` for request body encoding.
- UTF-8 decoding is used as a fallback when `RawContentStream` is returned.

---

## 4) Filesystem paths and module loading

### Checklist

- [x] Use `Join-Path` for path composition (portable separators).
- [x] Resolve files relative to `$PSScriptRoot` rather than hard-coded absolute paths.
- [x] Avoid Windows-only paths (drive letters, backslash assumptions).
- [x] Keep module import logic platform-neutral (`Get-ChildItem` + dot-sourcing).
- [ ] Consider deterministic function import ordering if startup-order issues ever appear across filesystems.

### Notes for this module

- Module function loading in `DattoRMM.psm1` is based on `$PSScriptRoot` + `Join-Path`.
- Smoke test path construction also uses `Join-Path`.

---

## 5) Cross-platform assumptions (Windows/macOS/Linux)

### Checklist

- [x] Avoid Windows-only APIs/assemblies that are unavailable in PS7 on Unix.
- [x] Avoid cmdlets that differ significantly between Windows PowerShell and PS7 without guards.
- [x] Keep transport/security behavior aligned with PS7 defaults (no legacy IE parsing assumptions).
- [x] Keep credential/auth flow based on .NET/PowerShell abstractions (`PSCredential`) rather than OS-specific stores.
- [x] Include at least one PS7 smoke-test path to validate import + auth + request flow.
- [ ] Consider running CI matrix validation on Windows, Linux, and macOS with `pwsh`.
- [ ] Consider replacing remaining `Write-Host` status/error outputs with pipeline-friendly messages (`Write-Verbose`, `Write-Warning`, `Write-Error`).

---

## Recommended verification commands (PS7)

```powershell
pwsh -NoLogo -NoProfile -Command "Import-Module ./DattoRMM.psd1 -Force"
pwsh -NoLogo -NoProfile -File ./tests/SmokeTest.ps1
```

If you add new API functions, re-run this checklist before release and include any compatibility exceptions in release notes.
