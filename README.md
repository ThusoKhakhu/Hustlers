# Hustlers

Angular frontend built with Angular CLI 22.

## Development

```bash
npm install
npm start
```

The app can run without a backend. To enable the Amplify Gen 3 browser client, provide these values before starting or building:

```bash
AMPLIFY_BACKEND_URL=https://your-backend.example \
AMPLIFY_BACKEND_PUBLISHABLE_KEY=your-publishable-key \
npm start
```

`npm run dev`, `npm start`, `npm run build`, and `npm run watch` generate a git-ignored Angular config module from those variables before invoking the Angular CLI. The `dev` script also lets Amplify Gen 3 `local run` start Angular with the local backend values it provides. The publishable key is intended for browser use; do not put a service-role credential in either variable. `getBackendClient()` in `src/app/backend.ts` returns the shared client and reports a clear error if either value is missing.

Build the static frontend with:

```bash
npm run build
```

Build output is written under `dist/`.
