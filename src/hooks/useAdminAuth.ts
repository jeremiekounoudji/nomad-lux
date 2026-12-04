import { useState } from 'react';
import { supabase } from '../lib/supabase';
import { useAuthStore } from '../lib/stores/authStore';

export const useAdminAuth = () => {
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const { clearAuth, setLoading } = useAuthStore();

  console.log('🔐 useAdminAuth hook initialized');

  const signInAdmin = async (email: string, password: string) => {
    try {
      console.log('🔑 Starting admin sign in for:', email);
      setIsLoading(true);
      setLoading(true);
      setError(null);

      // Step 1: Sign in with Supabase
      console.log('🔐 Step 1: Signing in with Supabase...');
      const { data: authData, error: authError } = await supabase.auth.signInWithPassword({
        email,
        password,
      });

      if (authError) {
        console.error('❌ Supabase sign in failed:', authError.message);
        throw new Error(authError.message);
      }

      if (!authData.user) {
        console.error('❌ No auth user returned');
        throw new Error('Sign in failed - no user data');
      }

      console.log('✅ Step 1 complete: Supabase sign in successful:', authData.user.email);

      // Step 2: Fetch user from database (this will be handled by useAuthInit)
      // The auth state change will trigger automatic user fetch
      console.log('✅ Admin sign in completed successfully!');
      return { user: null, error: null }; // User will be set by auth listener
    } catch (caught) {
      const error = caught as Error;
      console.error('❌ Admin sign in failed:', error);
      const errorMessage = error.message || 'Admin sign in failed';
      setError(errorMessage);
      return { user: null, error: errorMessage };
    } finally {
      setIsLoading(false);
      setLoading(false);
    }
  };

  const signOut = async () => {
    try {
      console.log('🚪 Signing out admin user...');
      // Don't set loading state for logout - it causes white screen blink
      // setIsLoading(true)
      // setLoading(true)

      // Clear auth state immediately to prevent UI issues
      clearAuth();

      const { error } = await supabase.auth.signOut();

      if (error) {
        console.error('❌ Sign out error:', error);
        // Don't throw error, still consider logout successful for UI purposes
        console.log('⚠️ Supabase signOut had error but continuing with logout');
      }

      console.log('✅ Admin signed out successfully');
      return { error: null };
    } catch (caught) {
      const error = caught as Error;
      console.error('❌ Sign out failed:', error);
      // Even if there's an error, clear the auth state
      clearAuth();
      const errorMessage = error.message || 'Sign out failed';
      setError(errorMessage);
      return { error: errorMessage };
    }
    // No finally block needed since we're not setting loading state
  };

  const clearError = () => setError(null);

  return {
    isLoading,
    error,
    signInAdmin,
    signOut,
    clearError,
  };
};
