# Changelog

## v0.6.2

- Install the ConnectRPC and gRPC clients, both transports and the Sentry
  integration by version. Each module now has its own tag at the same commit
  as the root module.
- Use `github.com/tkcrm/mx/launcher/ops/sentry` for Sentry. If you used a local
  replacement for `github.com/tkcrm/mx/ops/sentry`, update the import and
  remove that replacement.
- Update dependencies across all six modules, including OpenTelemetry v1.48.0
  in the root module.
