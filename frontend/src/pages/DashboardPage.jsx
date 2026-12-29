import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { Briefcase, CloudSun, Mic, TrendingUp, Wallet, ArrowRight } from 'lucide-react';
import { apiFetch } from '../lib/api';
import { useAuth } from '../context/AuthContext';
import { useToast } from '../context/ToastContext';

export default function DashboardPage() {
  const { user } = useAuth();
  const { addToast } = useToast();
  const isFarmer = user?.role !== 'labour';

  const [weather, setWeather] = useState({
    temp: '28°C',
    desc: 'Clear / Mild',
    city: 'Nashik, IN',
    live: false
  });
  const [stats, setStats] = useState({ primaryCount: 0, secondaryCount: 0, earnings: 0 });
  const [voiceInput, setVoiceInput] = useState('');
  const [voiceBusy, setVoiceBusy] = useState(false);

  useEffect(() => {
    const owmKey = import.meta.env.VITE_OPENWEATHER_API_KEY;
    if (owmKey) {
      fetch(`https://api.openweathermap.org/data/2.5/weather?q=Nashik,IN&units=metric&appid=${encodeURIComponent(owmKey)}`)
        .then((r) => (r.ok ? r.json() : null))
        .then((d) => {
          if (d?.main?.temp !== undefined) {
            setWeather({
              temp: `${Math.round(d.main.temp)}°C`,
              desc: d.weather?.[0]?.description || 'Clear',
              city: d.name || 'Nashik',
              live: true
            });
          }
        })
        .catch(() => {});
    }

    if (isFarmer) {
      apiFetch('/api/v1/jobs/')
        .then((res) => {
          const list = Array.isArray(res.data) ? res.data : [];
          setStats({ primaryCount: list.length, secondaryCount: list.filter((j) => j.status === 'open').length, earnings: 0 });
        })
        .catch(() => {});
    } else {
      Promise.all([
        apiFetch('/api/v1/jobs/all/').catch(() => ({ data: [] })),
        apiFetch('/api/v1/jobs/my-applications/').catch(() => ({ data: [] }))
      ]).then(([jobsRes, appsRes]) => {
        const jobs = Array.isArray(jobsRes.data) ? jobsRes.data : [];
        const apps = Array.isArray(appsRes.data) ? appsRes.data : [];
        const acceptedEarnings = apps
          .filter((a) => (a.status || '').toLowerCase() === 'accepted')
          .reduce((sum, a) => sum + Number(a.job?.wage_per_day || 0), 0);
        setStats({ primaryCount: jobs.length, secondaryCount: apps.length, earnings: acceptedEarnings });
      });
    }
  }, [isFarmer]);

  const handleVoiceTrigger = async (e) => {
    e.preventDefault();
    if (!voiceInput.trim()) return;
    setVoiceBusy(true);
    const webhook = import.meta.env.VITE_N8N_WEBHOOK_URL;
    try {
      if (webhook) {
        const res = await fetch(webhook, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ transcript: voiceInput.trim(), phone: user?.phone_number })
        });
        if (!res.ok) throw new Error('Voice workflow returned an error');
        addToast('Voice job request dispatched to n8n workflow!', 'success');
      } else {
        await apiFetch('/api/v1/voice-form/', {
          method: 'POST',
          body: JSON.stringify({ transcript: voiceInput.trim() })
        }).catch(() => {});
        addToast('Voice Assist processed (configure VITE_N8N_WEBHOOK_URL for live n8n automation).', 'info');
      }
      setVoiceInput('');
    } catch (err) {
      addToast(err.message, 'error');
    } finally {
      setVoiceBusy(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="font-display text-2xl font-bold text-stone-900">
            {isFarmer ? 'Farmer Operations Hub' : 'Worker Operations Hub'}
          </h1>
          <p className="text-sm text-stone-500">
            {isFarmer
              ? 'Manage farm labour hiring, monitor mandi price forecasts, and check local weather.'
              : 'Discover nearby farm jobs, track applications, and review your earnings.'}
          </p>
        </div>
        <Link
          to="/jobs"
          className="inline-flex items-center gap-2 px-4 py-2.5 bg-emerald-700 hover:bg-emerald-800 text-white rounded-xl text-sm font-semibold"
        >
          <Briefcase className="w-4 h-4" />
          <span>{isFarmer ? 'Post / Manage Jobs' : 'Browse Open Jobs'}</span>
        </Link>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
        <div className="bg-gradient-to-br from-emerald-700 to-teal-700 text-white rounded-2xl p-5 flex items-center justify-between">
          <div>
            <div className="text-xs uppercase tracking-wide text-emerald-100">
              {weather.live ? 'Live Weather' : 'Local Weather'} · {weather.city}
            </div>
            <div className="text-3xl font-display font-bold mt-1">{weather.temp}</div>
            <div className="text-sm text-emerald-50 capitalize">{weather.desc}</div>
          </div>
          <CloudSun className="w-10 h-10 text-emerald-100" />
        </div>

        <div className="bg-white border border-stone-200 rounded-2xl p-5 flex items-center gap-4">
          <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-700 flex items-center justify-center">
            <Briefcase className="w-5 h-5" />
          </div>
          <div>
            <div className="text-xs text-stone-500">{isFarmer ? 'Your Posted Jobs' : 'Available Farm Jobs'}</div>
            <div className="text-2xl font-display font-bold text-stone-900">{stats.primaryCount}</div>
          </div>
        </div>

        <div className="bg-white border border-stone-200 rounded-2xl p-5 flex items-center gap-4">
          <div className="w-11 h-11 rounded-xl bg-amber-50 text-amber-700 flex items-center justify-center">
            {isFarmer ? <TrendingUp className="w-5 h-5" /> : <Wallet className="w-5 h-5" />}
          </div>
          <div>
            <div className="text-xs text-stone-500">{isFarmer ? 'Active Open Drives' : 'Accepted Value'}</div>
            <div className="text-2xl font-display font-bold text-stone-900">
              {isFarmer ? stats.secondaryCount : `₹${stats.earnings}`}
            </div>
          </div>
        </div>
      </div>

      {isFarmer && (
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <form onSubmit={handleVoiceTrigger} className="bg-white border border-stone-200 rounded-2xl p-6 space-y-3">
            <div className="flex items-center gap-2 font-display font-bold text-stone-900">
              <Mic className="w-4 h-4 text-emerald-700" />
              <span>Voice-to-Job Assist (n8n)</span>
            </div>
            <p className="text-xs text-stone-500">
              Describe the workers you need (e.g., &ldquo;Need 4 workers for onion harvesting in Nashik at 500 rupees per day&rdquo;).
            </p>
            <div className="flex gap-2">
              <input
                value={voiceInput}
                onChange={(e) => setVoiceInput(e.target.value)}
                placeholder="Type or dictate job request..."
                className="flex-1 px-3.5 py-2 border border-stone-200 rounded-xl text-sm"
              />
              <button
                type="submit"
                disabled={voiceBusy}
                className="px-4 py-2 bg-emerald-700 hover:bg-emerald-800 text-white rounded-xl text-sm font-semibold disabled:opacity-60"
              >
                {voiceBusy ? 'Sending...' : 'Submit'}
              </button>
            </div>
          </form>

          <div className="bg-white border border-stone-200 rounded-2xl p-6 flex flex-col justify-between">
            <div>
              <h2 className="font-display font-bold text-stone-900 mb-1">Crop Market ML Intelligence</h2>
              <p className="text-sm text-stone-500">
                Run 7, 15, or 30-day XGBoost price forecasts trained on Agmarknet APMC mandi data.
              </p>
            </div>
            <Link
              to="/market"
              className="mt-4 inline-flex items-center gap-2 text-sm font-semibold text-emerald-700 hover:underline"
            >
              <span>Open Crop Price Forecaster</span>
              <ArrowRight className="w-4 h-4" />
            </Link>
          </div>
        </div>
      )}
    </div>
  );
}
