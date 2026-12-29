import React, { createContext, useContext, useState } from 'react';
import { apiFetch, clearSession, getStoredUser, getTokens, setSession } from '../lib/api';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => (getTokens().access ? getStoredUser() : null));

  const sendOtp = async (phoneNumber) => {
    return apiFetch('/api/v1/auth/send-otp/', {
      method: 'POST',
      body: JSON.stringify({ phone_number: phoneNumber })
    });
  };

  const verifyOtp = async (phoneNumber, otp, role) => {
    const res = await apiFetch('/api/v1/auth/verify-otp/', {
      method: 'POST',
      body: JSON.stringify({ phone_number: phoneNumber, otp, role })
    });
    const data = res.data || res;
    setSession(data.access, data.refresh, data.user);
    setUser(data.user);
    return data.user;
  };

  const logout = () => {
    clearSession();
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{ user, setUser, sendOtp, verifyOtp, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  return useContext(AuthContext);
}
