
import React, { createContext, useContext, ReactNode, useMemo } from "react";
import { Session, User } from "@supabase/supabase-js";
import { useAuth, UserProfileWithDisplayData } from "@/hooks/auth";

// Definir o tipo do contexto
interface AuthContextType {
  session: Session | null;
  user: User | null;
  userProfile: UserProfileWithDisplayData | null;
  isLoading: boolean;
  error: string | null;
  login: (email: string, password: string) => Promise<Session | null>;
  register: (email: string, password: string, name: string) => Promise<any>;
  logout: () => Promise<boolean>;
  resetPassword: (email: string) => Promise<boolean>;
  updateProfile: (profileData: Partial<UserProfileWithDisplayData>) => Promise<boolean>;
  updatePassword: (password: string) => Promise<boolean>;
  updateProStatus: (isPro: boolean) => Promise<boolean>;
  isAuthenticated: boolean;
  isPro: boolean;
}

const defaultAuthValue: AuthContextType = {
  session: null,
  user: null,
  userProfile: null,
  isLoading: false, // Changed to false for faster initial render
  error: null,
  login: async () => null,
  register: async () => null,
  logout: async () => false,
  resetPassword: async () => false,
  updateProfile: async () => false,
  updatePassword: async () => false,
  updateProStatus: async () => false,
  isAuthenticated: false,
  isPro: false,
};

const AuthContext = createContext<AuthContextType>(defaultAuthValue);

export const AuthProvider: React.FC<{ children: ReactNode }> = ({ children }) => {
  const auth = useAuth();

  // Memoize context value to prevent unnecessary re-renders
  const contextValue = useMemo(() => ({
    ...auth,
    isLoading: auth.isLoading ?? false,
    isAuthenticated: auth.isAuthenticated ?? false,
    isPro: auth.isPro ?? false,
  }), [
    auth.session,
    auth.user,
    auth.userProfile,
    auth.isLoading,
    auth.error,
    auth.isAuthenticated,
    auth.isPro
  ]);

  return (
    <AuthContext.Provider value={contextValue}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuthContext = (): AuthContextType => {
  const context = useContext(AuthContext);
  if (!context) {
    console.error('🔒 useAuthContext usado fora do AuthProvider - isso pode indicar um problema de segurança');
    // Log this security event
    if (typeof window !== 'undefined') {
      window.dispatchEvent(new CustomEvent('security-event', {
        detail: {
          type: 'Auth Context Access Error',
          details: { location: 'useAuthContext', error: 'Context not found' },
          severity: 'medium'
        }
      }));
    }
    return defaultAuthValue;
  }
  return context;
};
