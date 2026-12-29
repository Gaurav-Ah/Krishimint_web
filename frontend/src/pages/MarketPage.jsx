import React, { useState } from 'react';
import { TrendingUp, Sparkles } from 'lucide-react';
import { apiFetch } from '../lib/api';
import { useToast } from '../context/ToastContext';

const COMMODITIES = ['Onion', 'Tomato', 'Wheat', 'Soybean'];
const MANDIS = ['Nashik', 'Pune', 'Ahmednagar'];

export default function MarketPage() {
  const { addToast } = useToast();
  const [commodity, setCommodity] = useState('Onion');
  const [market, setMarket] = useState('Nashik');
  const [horizon, setHorizon] = useState(15);
  const [loading, setLoading] = useState(false);
  const [forecast, setForecast] = useState(null);

  const handleForecast = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const res = await apiFetch(
        `/api/v1/market/forecast/?commodity=${encodeURIComponent(commodity)}&market=${encodeURIComponent(market)}&horizon=${horizon}`
      );
      setForecast(res.data || res);
    } catch (err) {
      addToast(err.message, 'error');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="font-display text-2xl font-bold text-stone-900">Crop Market ML Intelligence</h1>
        <p className="text-sm text-stone-500">Multi-horizon XGBoost price forecasting using Agmarknet APMC mandi datasets.</p>
      </div>

      <form onSubmit={handleForecast} className="bg-white border border-stone-200 rounded-2xl p-5 grid grid-cols-1 sm:grid-cols-4 gap-3 items-end">
        <div>
          <label className="block text-xs font-semibold text-stone-600 mb-1">Commodity</label>
          <select value={commodity} onChange={(e) => setCommodity(e.target.value)} className="w-full px-3 py-2 border border-stone-200 rounded-xl text-sm">
            {COMMODITIES.map((c) => <option key={c} value={c}>{c}</option>)}
          </select>
        </div>
        <div>
          <label className="block text-xs font-semibold text-stone-600 mb-1">Mandi Market</label>
          <select value={market} onChange={(e) => setMarket(e.target.value)} className="w-full px-3 py-2 border border-stone-200 rounded-xl text-sm">
            {MANDIS.map((m) => <option key={m} value={m}>{m}</option>)}
          </select>
        </div>
        <div>
          <label className="block text-xs font-semibold text-stone-600 mb-1">Horizon</label>
          <select value={horizon} onChange={(e) => setHorizon(Number(e.target.value))} className="w-full px-3 py-2 border border-stone-200 rounded-xl text-sm">
            <option value={7}>7 Days</option>
            <option value={15}>15 Days</option>
            <option value={30}>30 Days</option>
          </select>
        </div>
        <button
          type="submit"
          disabled={loading}
          className="py-2 px-4 bg-emerald-700 hover:bg-emerald-800 text-white rounded-xl text-sm font-semibold flex items-center justify-center gap-1.5"
        >
          <TrendingUp className="w-4 h-4" />
          <span>{loading ? 'Forecasting...' : 'Run ML Forecast'}</span>
        </button>
      </form>

      {forecast && forecast.forecast_available ? (
        <div className="bg-white border border-stone-200 rounded-2xl p-6 space-y-5">
          <div className="flex flex-wrap items-center justify-between gap-4">
            <div>
              <div className="text-xs font-semibold text-stone-500 uppercase">
                {forecast.commodity} · {forecast.market} ({forecast.horizon_days}d)
              </div>
              <div className="text-3xl font-display font-extrabold text-emerald-700 mt-1">
                ₹{forecast.predicted_price} <span className="text-sm font-normal text-stone-500">{forecast.unit}</span>
              </div>
            </div>
            <span className="px-3 py-1 rounded-full text-xs font-bold bg-emerald-50 text-emerald-800 inline-flex items-center gap-1">
              <Sparkles className="w-3.5 h-3.5" />
              Trend: {forecast.trend_direction} ({forecast.price_change_pct}%)
            </span>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 text-sm">
            <div className="p-3 bg-stone-50 rounded-xl">
              <div className="text-xs text-stone-500">Latest Observed</div>
              <div className="font-bold text-stone-900">₹{forecast.latest_observed_price}</div>
            </div>
            <div className="p-3 bg-stone-50 rounded-xl">
              <div className="text-xs text-stone-500">Expected Range</div>
              <div className="font-bold text-stone-900">
                ₹{forecast.expected_price_range?.min} – ₹{forecast.expected_price_range?.max}
              </div>
            </div>
            <div className="p-3 bg-stone-50 rounded-xl">
              <div className="text-xs text-stone-500">Holdout MAE</div>
              <div className="font-bold text-stone-900">₹{forecast.model_metadata?.holdout_mae}</div>
            </div>
          </div>

          <p className="text-xs text-stone-500">{forecast.disclaimer}</p>
        </div>
      ) : forecast ? (
        <div className="bg-amber-50 border border-amber-200 rounded-2xl p-6 text-sm text-amber-900">
          {forecast.reason || 'No validated model available for this commodity/market combination.'}
        </div>
      ) : (
        <div className="bg-white border border-dashed border-stone-300 rounded-2xl p-10 text-center text-sm text-stone-500">
          Select a commodity, mandi, and horizon above to generate an XGBoost price forecast.
        </div>
      )}
    </div>
  );
}
