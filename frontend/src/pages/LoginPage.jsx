import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Sprout, Phone, ShieldCheck } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { useToast } from '../context/ToastContext';

export default function LoginPage() {
  const { sendOtp, verifyOtp } = useAuth();
  const { addToast } = useToast();
  const navigate = useNavigate();

  const [role, setRole] = useState('farmer');
  const [phone, setPhone] = useState('');
  const [otp, setOtp] = useState('');
  const [demoOtp, setDemoOtp] = useState('');
  const [step, setStep] = useState('phone'); // phone | otp
  const [loading, setLoading] = useState(false);

  const handleSendOtp = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const res = await sendOtp(phone.trim());
      const code = res?.data?.demo_otp || '';
      setDemoOtp(code);
      setStep('otp');
      addToast(
        code ? `Demo Mode — Your OTP is: ${code}` : 'OTP sent! Check your phone.',
        'success'
      );
    } catch (err) {
      addToast(err.message, 'error');
    } finally {
      setLoading(false);
    }
  };

  const handleVerifyOtp = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      await verifyOtp(phone.trim(), otp.trim(), role);
      addToast('Signed in to KRISHIMENT!', 'success');
      navigate('/dashboard');
    } catch (err) {
      addToast(err.message, 'error');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-emerald-50 via-stone-50 to-amber-50 p-4">
      <div className="w-full max-w-md bg-white border border-stone-200 rounded-2xl shadow-sm p-8">
        <div className="flex flex-col items-center text-center mb-6">
          <div className="w-12 h-12 rounded-2xl bg-emerald-700 text-white flex items-center justify-center mb-3">
            <Sprout className="w-6 h-6" />
          </div>
          <h1 className="font-display text-2xl font-bold text-stone-900">KRISHIMENT</h1>
          <p className="text-sm text-stone-500 mt-1">Farmer–Labour Hiring &amp; Crop Market Intelligence</p>
        </div>

        <div className="grid grid-cols-2 gap-2 p-1 bg-stone-100 rounded-xl mb-5">
          {['farmer', 'labour'].map((r) => (
            <button
              key={r}
              type="button"
              onClick={() => setRole(r)}
              className={`py-2 rounded-lg text-sm font-semibold capitalize transition-colors ${
                role === r ? 'bg-white text-emerald-800 shadow-sm' : 'text-stone-500'
              }`}
            >
              {r}
            </button>
          ))}
        </div>

        {step === 'phone' ? (
          <form onSubmit={handleSendOtp} className="space-y-4">
            <div>
              <label className="block text-sm font-medium text-stone-700 mb-1">Phone Number</label>
              <div className="relative">
                <Phone className="w-4 h-4 text-stone-400 absolute left-3.5 top-3" />
                <input
                  type="tel"
                  required
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                  placeholder="9876543210"
                  className="w-full pl-10 pr-4 py-2.5 border border-stone-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-emerald-600"
                />
              </div>
            </div>
            <button
              type="submit"
              disabled={loading}
              className="w-full py-2.5 bg-emerald-700 hover:bg-emerald-800 text-white rounded-xl text-sm font-semibold transition-colors disabled:opacity-60"
            >
              {loading ? 'Sending OTP...' : 'Send OTP'}
            </button>
          </form>
        ) : (
          <form onSubmit={handleVerifyOtp} className="space-y-4">
            {demoOtp ? (
              <div className="p-3.5 rounded-xl bg-emerald-50 border border-emerald-200 text-xs text-emerald-900 flex items-center justify-between gap-3">
                <div>
                  <strong>Demo Mode</strong> — Your OTP is: <span className="font-mono font-bold text-sm">{demoOtp}</span>
                </div>
                <button
                  type="button"
                  onClick={() => setOtp(demoOtp)}
                  className="px-2.5 py-1.5 bg-emerald-700 hover:bg-emerald-800 text-white rounded-lg font-semibold shrink-0"
                >
                  Auto-fill OTP
                </button>
              </div>
            ) : (
              <div className="p-3 rounded-xl bg-amber-50 border border-amber-200 text-xs text-amber-800">
                Enter the 6-digit OTP sent to your phone.
              </div>
            )}
            <div>
              <label className="block text-sm font-medium text-stone-700 mb-1">Enter 6-Digit OTP</label>
              <div className="relative">
                <ShieldCheck className="w-4 h-4 text-stone-400 absolute left-3.5 top-3" />
                <input
                  type="text"
                  required
                  maxLength={6}
                  value={otp}
                  onChange={(e) => setOtp(e.target.value)}
                  placeholder="123456"
                  className="w-full pl-10 pr-4 py-2.5 border border-stone-200 rounded-xl text-sm tracking-widest focus:outline-none focus:ring-2 focus:ring-emerald-600"
                />
              </div>
            </div>
            <button
              type="submit"
              disabled={loading}
              className="w-full py-2.5 bg-emerald-700 hover:bg-emerald-800 text-white rounded-xl text-sm font-semibold transition-colors disabled:opacity-60"
            >
              {loading ? 'Verifying...' : `Verify & Sign In as ${role}`}
            </button>
            <button
              type="button"
              onClick={() => setStep('phone')}
              className="w-full text-xs text-stone-500 hover:text-stone-700"
            >
              Change phone number
            </button>
          </form>
        )}

        <div className="mt-6 pt-4 border-t border-stone-100 flex items-center justify-between text-xs text-stone-500">
          <Link to="/schemes" className="text-emerald-700 font-semibold hover:underline">Browse Govt Schemes</Link>
          <div className="flex gap-2">
            <Link to="/privacy" className="hover:underline">Privacy</Link>
            <span>·</span>
            <Link to="/terms" className="hover:underline">Terms</Link>
          </div>
        </div>
      </div>
    </div>
  );
}
