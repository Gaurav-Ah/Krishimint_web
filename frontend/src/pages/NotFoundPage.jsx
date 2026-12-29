import React from 'react';
import { Link } from 'react-router-dom';

export default function NotFoundPage() {
  return (
    <div className="min-h-screen flex items-center justify-center bg-stone-50 p-6">
      <div className="bg-white border border-stone-200 rounded-2xl p-10 max-w-md text-center shadow-sm">
        <div className="text-5xl font-display font-extrabold text-emerald-700 mb-2">404</div>
        <h1 className="text-xl font-bold text-stone-900 mb-2">Page Not Found</h1>
        <p className="text-sm text-stone-500 mb-6">The route you requested does not exist.</p>
        <Link to="/dashboard" className="inline-block px-5 py-2.5 bg-emerald-700 text-white rounded-xl text-sm font-semibold hover:bg-emerald-800">
          Go to Dashboard
        </Link>
      </div>
    </div>
  );
}
