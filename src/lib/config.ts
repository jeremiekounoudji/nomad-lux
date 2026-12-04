// Configuration from environment variables.
//
// SECURITY: every VITE_* variable is bundled into the browser. Only public values
// (Supabase URL + anon key) may live here. Secret keys, webhook
// secrets and admin credentials belong in Supabase Edge Function secrets.

function getRequiredEnvVar(name: string): string {
  const value = import.meta.env[name];
  if (!value) {
    throw new Error(`Required environment variable ${name} is not set`);
  }
  return value;
}

const isProduction = import.meta.env.MODE === 'production';
const isDevelopment = import.meta.env.MODE === 'development';

export const config = {
  supabase: {
    url: getRequiredEnvVar('VITE_SUPABASE_URL'),
    anonKey: getRequiredEnvVar('VITE_SUPABASE_ANON_KEY'),
    projectId: getRequiredEnvVar('VITE_PROJECT_ID'),
  },

  isDevelopment,
  isProduction,

  app: {
    name: 'Nomad Lux',
    description: 'Premium property rental platform',
    version: '1.0.0',
  },
};
