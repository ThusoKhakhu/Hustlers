import { createClient } from '@aws-amplifygen3/backend-client-js';
import { amplifyBackendConfig } from './amplify-config.generated';

let client: ReturnType<typeof createClient<any>> | undefined;

/** Return the shared Gen 3 browser client once backend settings are available. */
export function getBackendClient() {
  if (!amplifyBackendConfig.url || !amplifyBackendConfig.publishableKey) {
    throw new Error(
      'Amplify backend is not configured. Set AMPLIFY_BACKEND_URL and AMPLIFY_BACKEND_PUBLISHABLE_KEY before starting or building the app.',
    );
  }

  client ??= createClient(amplifyBackendConfig.url, amplifyBackendConfig.publishableKey);
  return client;
}
