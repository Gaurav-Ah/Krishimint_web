const API_BASE = (import.meta.env.VITE_API_URL || '').replace(/\/$/, '');

const ACCESS_KEY = 'krishiment_access';
const REFRESH_KEY = 'krishiment_refresh';
const USER_KEY = 'krishiment_user';

export function getTokens() {
  return {
    access: localStorage.getItem(ACCESS_KEY),
    refresh: localStorage.getItem(REFRESH_KEY)
  };
}

export function setSession(access, refresh, user) {
  if (access) localStorage.setItem(ACCESS_KEY, access);
  if (refresh) localStorage.setItem(REFRESH_KEY, refresh);
  if (user) localStorage.setItem(USER_KEY, JSON.stringify(user));
}

export function clearSession() {
  localStorage.removeItem(ACCESS_KEY);
  localStorage.removeItem(REFRESH_KEY);
  localStorage.removeItem(USER_KEY);
}

export function getStoredUser() {
  try {
    const raw = localStorage.getItem(USER_KEY);
    return raw ? JSON.parse(raw) : null;
  } catch {
    return null;
  }
}

async function tryRefreshToken() {
  const { refresh } = getTokens();
  if (!refresh) return false;
  try {
    const res = await fetch(`${API_BASE}/api/v1/auth/refresh/`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refresh })
    });
    if (!res.ok) return false;
    const data = await res.json();
    if (data.access) {
      setSession(data.access, data.refresh || refresh);
      return true;
    }
    return false;
  } catch {
    return false;
  }
}

export async function apiFetch(endpoint, options = {}, retried = false) {
  const { access } = getTokens();
  const headers = {
    'Content-Type': 'application/json',
    ...(options.headers || {})
  };
  if (access) {
    headers.Authorization = `Bearer ${access}`;
  }

  const res = await fetch(`${API_BASE}${endpoint}`, {
    ...options,
    headers
  });

  if (res.status === 401 && !retried && !endpoint.includes('/auth/')) {
    const refreshed = await tryRefreshToken();
    if (refreshed) {
      return apiFetch(endpoint, options, true);
    }
    clearSession();
    throw new Error('Session expired. Please sign in again.');
  }

  const json = await res.json().catch(() => ({}));
  if (!res.ok || json.success === false) {
    const msg = json.message || json.detail || `Request failed (${res.status})`;
    throw new Error(msg);
  }
  return json;
}
