import { writeFile } from 'node:fs/promises';

const url = process.env.AMPLIFY_BACKEND_URL;
const publishableKey = process.env.AMPLIFY_BACKEND_PUBLISHABLE_KEY;

if ((url === undefined) !== (publishableKey === undefined)) {
  throw new Error(
    'Amplify backend configuration is incomplete. Set both AMPLIFY_BACKEND_URL and AMPLIFY_BACKEND_PUBLISHABLE_KEY, or leave both unset.',
  );
}

const config = {
  url: url ?? '',
  publishableKey: publishableKey ?? '',
};

const source = `// Generated before each Angular build or dev-server start. Do not commit values here.\nexport const amplifyBackendConfig = ${JSON.stringify(config, null, 2)} as const;\n`;

await writeFile(new URL('../src/app/amplify-config.generated.ts', import.meta.url), source);
