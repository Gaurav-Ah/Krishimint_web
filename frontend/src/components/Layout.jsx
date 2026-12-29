import React, { useState } from 'react';
import { Link, NavLink, useNavigate } from 'react-router-dom';
import {
  LayoutDashboard,
  Sprout,
  Briefcase,
  TrendingUp,
  Landmark,
  User,
  LogOut,
  Menu,
  X
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';

export default function Layout({ children }) {
  const [open, setOpen] = useState(false);
  const { user, logout } = useAuth();
  const navigate = useNavigate();

  const isFarmer = user?.role !== 'labour';

  const navItems = [
    { to: '/dashboard', label: isFarmer ? 'Farmer Hub' : 'Worker Hub', icon: LayoutDashboard },
    { to: '/jobs', label: isFarmer ? 'Hire & Manage Jobs' : 'Find Farm Jobs', icon: Briefcase },
    ...(isFarmer ? [{ to: '/market', label: 'Crop ML Advisory', icon: TrendingUp }] : []),
    { to: '/schemes', label: 'Govt Schemes', icon: Landmark },
    { to: '/profile', label: 'Profile', icon: User }
  ];

  const handleLogout = () => {
    logout();
    navigate('/login');
  };

  return (
    <div className="min-h-screen flex bg-stone-50">
      <aside className="hidden lg:flex lg:flex-col lg:w-64 bg-white border-r border-stone-200 fixed inset-y-0 left-0 z-30">
        <div className="h-16 px-6 flex items-center gap-2.5 border-b border-stone-100">
          <div className="w-9 h-9 rounded-xl bg-emerald-700 text-white flex items-center justify-center">
            <Sprout className="w-5 h-5" />
          </div>
          <span className="font-display font-bold text-lg tracking-tight text-stone-900">KRISHIMENT</span>
        </div>

        <nav className="flex-1 p-4 space-y-1 overflow-y-auto" aria-label="Sidebar navigation">
          {navItems.map(({ to, label, icon: Icon }) => (
            <NavLink
              key={to}
              to={to}
              className={({ isActive }) =>
                `flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-medium transition-colors ${
                  isActive
                    ? 'bg-emerald-50 text-emerald-800'
                    : 'text-stone-600 hover:bg-stone-100 hover:text-stone-900'
                }`
              }
            >
              <Icon className="w-4 h-4" />
              <span>{label}</span>
            </NavLink>
          ))}
        </nav>

        <div className="p-4 border-t border-stone-100 space-y-3">
          <div className="px-3 py-2 bg-stone-50 rounded-xl">
            <div className="text-sm font-semibold text-stone-900 truncate">{user?.phone_number || 'Member'}</div>
            <div className="text-xs text-emerald-700 font-semibold uppercase">{user?.role || 'farmer'}</div>
          </div>
          <button
            onClick={handleLogout}
            className="w-full flex items-center gap-2.5 px-3.5 py-2 rounded-xl text-sm font-medium text-rose-600 hover:bg-rose-50 transition-colors"
          >
            <LogOut className="w-4 h-4" />
            <span>Sign Out</span>
          </button>
          <div className="flex items-center gap-3 px-3 text-xs text-stone-400">
            <Link to="/privacy" className="hover:text-stone-600">Privacy</Link>
            <span>·</span>
            <Link to="/terms" className="hover:text-stone-600">Terms</Link>
          </div>
        </div>
      </aside>

      <div className="flex-1 lg:pl-64 flex flex-col min-w-0">
        <header className="lg:hidden sticky top-0 z-20 h-16 bg-white/95 backdrop-blur border-b border-stone-200 px-4 flex items-center justify-between">
          <Link to="/dashboard" className="flex items-center gap-2 font-display font-bold text-stone-900">
            <div className="w-8 h-8 rounded-lg bg-emerald-700 text-white flex items-center justify-center">
              <Sprout className="w-4 h-4" />
            </div>
            <span>KRISHIMENT</span>
          </Link>
          <button
            onClick={() => setOpen(!open)}
            className="p-2 rounded-lg border border-stone-200 text-stone-700"
            aria-label="Toggle menu"
          >
            {open ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
          </button>
        </header>

        {open && (
          <div className="lg:hidden fixed inset-0 z-40 bg-stone-900/40" onClick={() => setOpen(false)}>
            <div className="w-72 bg-white h-full p-4 flex flex-col justify-between" onClick={(e) => e.stopPropagation()}>
              <nav className="space-y-1">
                {navItems.map(({ to, label, icon: Icon }) => (
                  <NavLink
                    key={to}
                    to={to}
                    onClick={() => setOpen(false)}
                    className={({ isActive }) =>
                      `flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-medium ${
                        isActive ? 'bg-emerald-50 text-emerald-800' : 'text-stone-600'
                      }`
                    }
                  >
                    <Icon className="w-4 h-4" />
                    <span>{label}</span>
                  </NavLink>
                ))}
              </nav>
              <button
                onClick={handleLogout}
                className="flex items-center gap-2.5 px-3.5 py-2.5 rounded-xl text-sm font-medium text-rose-600 hover:bg-rose-50"
              >
                <LogOut className="w-4 h-4" />
                <span>Sign Out</span>
              </button>
            </div>
          </div>
        )}

        <main className="flex-1 p-4 sm:p-6 lg:p-8 max-w-7xl w-full mx-auto">{children}</main>
      </div>
    </div>
  );
}
