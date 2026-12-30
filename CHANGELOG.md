# Changelog

## 1.0.1 (2026-12-30)

- The release is built with Go 1.27.5 and `golang.org/x/net` v0.65.0. They correct known
  vulnerabilities in `net/http`, HTTP/2, `encoding/json` and `mime/multipart`.
  `govulncheck` finds none in this release.
- `tags` with more than 500 characters, and `start_kw`, `success_kw` or `failure_kw` with
  more than 200 characters, are an error in the plan. Before, the server rejected them
  during the apply.
- The client sends no request when the identifier of a check has a character other than a
  letter, a digit or a hyphen. Such an identifier in the state could move a request to a
  different endpoint.

## 1.0.0 (2026-10-09)

- Resource `healthchecksio_check` with each field of the API v3, import by unique_key, UUID
  or identity.
- List resource `healthchecksio_check`.
- Data sources: `healthchecksio_check`, `healthchecksio_checks`, `healthchecksio_channels`,
  `healthchecksio_badges`, `healthchecksio_pings`, `healthchecksio_ping_body`,
  `healthchecksio_flips` and `healthchecksio_status`.
- Actions `healthchecksio_pause` and `healthchecksio_resume`.
- Signed releases with a build provenance attestation.
