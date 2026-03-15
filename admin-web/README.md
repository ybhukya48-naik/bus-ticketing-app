# Admin Web Panels

Static admin/operator dashboard pages for operational visibility and basic management workflows.

## Included Pages

- index.html: admin panel
- operator.html: operator panel

## Run Locally

```bash
cd admin-web
python3 -m http.server 9090
```

Open:

- http://localhost:9090/index.html
- http://localhost:9090/operator.html

## Scope

- Lightweight static UI layer
- Useful for demos and internal operations
- Separate from Flutter mobile/web client

## Current Limitations

- No modern bundling/build pipeline
- Limited component reuse and testability
- Security hardening depends on deployment environment

## Recommended Next Improvements

- Move to a componentized framework (React/Vue) or Flutter web admin if desired
- Add centralized auth/session handling and role guard checks
- Add API client abstraction and robust error boundaries
- Add accessibility and responsive improvements
