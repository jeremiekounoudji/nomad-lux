// Configuration from environment variables.
//
// SECURITY: every VITE_* variable is bundled into the browser. Only public values
// (Supabase URL + anon key, FedaPay PUBLIC key) may live here. Secret keys, webhook
// secrets and admin credentials belong in Supabase Edge Function secrets.

function getRequiredEnvVar(name: string): string {
  const value = import.meta.env[name];
  if (!value) {
    throw new Error(`Required environment variable ${name} is not set`);
  }
  return value;
}

function getOptionalEnvVar(name: string): string {
  return import.meta.env[name] || '';
}

const isProduction = import.meta.env.MODE === 'production';
const isDevelopment = import.meta.env.MODE === 'development';

// FedaPay environment: 'live' only when explicitly requested, otherwise sandbox.
const fedapayEnvironment: 'sandbox' | 'live' =
  getOptionalEnvVar('VITE_FEDAPAY_ENV') === 'live' ? 'live' : 'sandbox';

const fedapayPublicKey =
  fedapayEnvironment === 'live'
    ? getRequiredEnvVar('VITE_FEDAPAY_PUBLIC_KEY')
    : getRequiredEnvVar('VITE_FEDAPAY_SANDBOX_PUBLIC_KEY');

export const config = {
  supabase: {
    url: getRequiredEnvVar('VITE_SUPABASE_URL'),
    anonKey: getRequiredEnvVar('VITE_SUPABASE_ANON_KEY'),
    projectId: getRequiredEnvVar('VITE_PROJECT_ID'),
  },

  fedapay: {
    environment: fedapayEnvironment,
    current: {
      publicKey: fedapayPublicKey,
    },
  },

  isDevelopment,
  isProduction,

  app: {
    name: 'Nomad Lux',
    description: 'Premium property rental platform',
    version: '1.0.0',
  },
};
