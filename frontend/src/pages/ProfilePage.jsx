import React, { useEffect, useState } from 'react';
import { Save } from 'lucide-react';
import { apiFetch } from '../lib/api';
import { useAuth } from '../context/AuthContext';
import { useToast } from '../context/ToastContext';

export default function ProfilePage() {
  const { user } = useAuth();
  const { addToast } = useToast();
  const isFarmer = user?.role !== 'labour';

  const [name, setName] = useState('');
  const [village, setVillage] = useState('');
  const [dailyWage, setDailyWage] = useState('500');
  const [skills, setSkills] = useState('');
  const [available, setAvailable] = useState(true);
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    const endpoint = isFarmer ? '/api/v1/farmer/profile/' : '/api/v1/labour/profile/';
    apiFetch(endpoint)
      .then((res) => {
        const d = res.data || {};
        setName(d.name || '');
        setVillage(d.village || d.district || '');
        if (d.daily_wage) setDailyWage(String(d.daily_wage));
        if (Array.isArray(d.skills)) setSkills(d.skills.join(', '));
        if (d.is_available !== undefined) setAvailable(Boolean(d.is_available));
      })
      .catch(() => {});
  }, [isFarmer]);

  const handleSave = async (e) => {
    e.preventDefault();
    setSaving(true);
    const endpoint = isFarmer ? '/api/v1/farmer/profile/' : '/api/v1/labour/profile/';
    const payload = isFarmer
      ? { name, village }
      : {
          name,
          daily_wage: Number(dailyWage) || 500,
          skills: skills.split(',').map((s) => s.trim()).filter(Boolean),
          is_available: available
        };

    try {
      await apiFetch(endpoint, { method: 'PUT', body: JSON.stringify(payload) });
      addToast('Profile updated!', 'success');
    } catch (err) {
      addToast(err.message, 'error');
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="max-w-2xl space-y-6">
      <div>
        <h1 className="font-display text-2xl font-bold text-stone-900">
          {isFarmer ? 'Farmer Profile' : 'Worker Profile'}
        </h1>
        <p className="text-sm text-stone-500">Phone: {user?.phone_number}</p>
      </div>

      <form onSubmit={handleSave} className="bg-white border border-stone-200 rounded-2xl p-6 space-y-4">
        <div>
          <label className="block text-sm font-medium text-stone-700 mb-1">Full Name</label>
          <input
            required
            value={name}
            onChange={(e) => setName(e.target.value)}
            className="w-full px-3.5 py-2 border border-stone-200 rounded-xl text-sm"
          />
        </div>

        {isFarmer ? (
          <div>
            <label className="block text-sm font-medium text-stone-700 mb-1">Village / District</label>
            <input
              value={village}
              onChange={(e) => setVillage(e.target.value)}
              className="w-full px-3.5 py-2 border border-stone-200 rounded-xl text-sm"
            />
          </div>
        ) : (
          <>
            <div>
              <label className="block text-sm font-medium text-stone-700 mb-1">Daily Wage (₹)</label>
              <input
                type="number"
                value={dailyWage}
                onChange={(e) => setDailyWage(e.target.value)}
                className="w-full px-3.5 py-2 border border-stone-200 rounded-xl text-sm"
              />
            </div>
            <div>
              <label className="block text-sm font-medium text-stone-700 mb-1">Skills (comma-separated)</label>
              <input
                value={skills}
                onChange={(e) => setSkills(e.target.value)}
                placeholder="Harvesting, Irrigation, Sowing"
                className="w-full px-3.5 py-2 border border-stone-200 rounded-xl text-sm"
              />
            </div>
            <label className="flex items-center gap-2 text-sm text-stone-700">
              <input type="checkbox" checked={available} onChange={(e) => setAvailable(e.target.checked)} />
              <span>Available for work</span>
            </label>
          </>
        )}

        <button
          type="submit"
          disabled={saving}
          className="inline-flex items-center gap-2 px-5 py-2.5 bg-emerald-700 hover:bg-emerald-800 text-white rounded-xl text-sm font-semibold disabled:opacity-60"
        >
          <Save className="w-4 h-4" />
          <span>{saving ? 'Saving...' : 'Save Profile'}</span>
        </button>
      </form>
    </div>
  );
}
