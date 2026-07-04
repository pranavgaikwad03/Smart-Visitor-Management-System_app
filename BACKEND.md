# Backend integration

Firebase has been removed from the VeriGo frontend apps. The apps are now **backend-agnostic** and ready to be wired to your own services (REST, GraphQL, etc.).

## Where to plug in your API

- **Auth**: In each app, edit `verigo_frontend/<app>/lib/providers/auth_provider.dart`. Implement `login()`, `logout()`, and `register()` to call your auth API (e.g. `POST /api/v1/auth/login`) and set `_userData` on success.
- **Data**: In each app, the providers under `lib/providers/` (e.g. `visitor_provider.dart`, `user_provider.dart`, `society_provider.dart`) contain `// TODO:` comments showing where to load/save data via your API.

## API reference

See `api_authentication_specification.md` and `api_authentication_summary_table.md` in the project root for auth and API details you can implement on your backend.
