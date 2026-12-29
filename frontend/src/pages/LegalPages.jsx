import React from 'react';
import { Link } from 'react-router-dom';

export function PrivacyPage() {
  return (
    <div className="min-h-screen bg-stone-50 py-12 px-4">
      <div className="max-w-3xl mx-auto bg-white border border-stone-200 rounded-2xl p-8 space-y-4">
        <h1 className="font-display text-2xl font-bold text-stone-900">Privacy Policy — KRISHIMENT</h1>
        <p className="text-xs text-stone-500">Last updated: December 2026 · Developer: Gaurav Ahire</p>
        <p className="text-sm text-stone-600">
          KRISHIMENT collects your phone number, role (Farmer or Labour), and job/profile details solely to enable OTP authentication, workforce matching, and agricultural market insights.
        </p>
        <p className="text-sm text-stone-600">
          Contact for data inquiries or deletion: <a href="mailto:gauravahire098@gmail.com" className="text-emerald-700 underline">gauravahire098@gmail.com</a>.
        </p>
        <Link to="/dashboard" className="inline-block text-sm font-semibold text-emerald-700 hover:underline">← Back to App</Link>
      </div>
    </div>
  );
}

export function TermsPage() {
  return (
    <div className="min-h-screen bg-stone-50 py-12 px-4">
      <div className="max-w-3xl mx-auto bg-white border border-stone-200 rounded-2xl p-8 space-y-4">
        <h1 className="font-display text-2xl font-bold text-stone-900">Terms of Service — KRISHIMENT</h1>
        <p className="text-xs text-stone-500">Last updated: December 2026 · Developer: Gaurav Ahire</p>
        <p className="text-sm text-stone-600">
          Crop price forecasts are statistical estimates derived from historical Agmarknet APMC mandi data and do not guarantee actual farm-gate or auction prices.
        </p>
        <p className="text-sm text-stone-600">
          Support: <a href="mailto:gauravahire098@gmail.com" className="text-emerald-700 underline">gauravahire098@gmail.com</a>.
        </p>
        <Link to="/dashboard" className="inline-block text-sm font-semibold text-emerald-700 hover:underline">← Back to App</Link>
      </div>
    </div>
  );
}
