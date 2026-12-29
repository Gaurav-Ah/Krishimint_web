import React, { useCallback, useEffect, useState } from 'react';
import { Briefcase, Plus, Check, X, Search } from 'lucide-react';
import { apiFetch } from '../lib/api';
import { useAuth } from '../context/AuthContext';
import { useToast } from '../context/ToastContext';

export default function JobsPage() {
  const { user } = useAuth();
  const { addToast } = useToast();
  const isFarmer = user?.role !== 'labour';

  const [jobs, setJobs] = useState([]);
  const [applications, setApplications] = useState([]);
  const [selectedJobId, setSelectedJobId] = useState(null);
  const [jobApps, setJobApps] = useState([]);
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const [newJob, setNewJob] = useState({
    title: '',
    work_type: 'harvesting',
    workers_required: 3,
    wage_per_day: 500,
    description: ''
  });

  const loadData = useCallback(async () => {
    setLoading(true);
    try {
      if (isFarmer) {
        const res = await apiFetch('/api/v1/jobs/');
        setJobs(Array.isArray(res.data) ? res.data : []);
      } else {
        const [jobsRes, appsRes] = await Promise.all([
          apiFetch('/api/v1/jobs/all/'),
          apiFetch('/api/v1/jobs/my-applications/').catch(() => ({ data: [] }))
        ]);
        setJobs(Array.isArray(jobsRes.data) ? jobsRes.data : []);
        setApplications(Array.isArray(appsRes.data) ? appsRes.data : []);
      }
    } catch (err) {
      addToast(err.message, 'error');
    } finally {
      setLoading(false);
    }
  }, [isFarmer, addToast]);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const handleCreateJob = async (e) => {
    e.preventDefault();
    try {
      await apiFetch('/api/v1/jobs/', {
        method: 'POST',
        body: JSON.stringify(newJob)
      });
      addToast('Job posted successfully!', 'success');
      setNewJob({ title: '', work_type: 'harvesting', workers_required: 3, wage_per_day: 500, description: '' });
      loadData();
    } catch (err) {
      addToast(err.message, 'error');
    }
  };

  const viewApplications = async (jobId) => {
    setSelectedJobId(jobId);
    try {
      const res = await apiFetch(`/api/v1/jobs/${jobId}/applications/`);
      setJobApps(Array.isArray(res.data) ? res.data : []);
    } catch (err) {
      addToast(err.message, 'error');
    }
  };

  const handleDecision = async (appId, action) => {
    try {
      await apiFetch(`/api/v1/jobs/applications/${appId}/${action}/`, { method: 'POST' });
      addToast(`Application ${action}ed`, 'success');
      if (selectedJobId) viewApplications(selectedJobId);
    } catch (err) {
      addToast(err.message, 'error');
    }
  };

  const handleApply = async (jobId) => {
    try {
      await apiFetch(`/api/v1/jobs/${jobId}/apply/`, { method: 'POST' });
      addToast('Applied to job!', 'success');
      loadData();
    } catch (err) {
      addToast(err.message, 'error');
    }
  };

  const filtered = jobs.filter((j) => {
    if (!search.trim()) return true;
    const q = search.toLowerCase();
    return (j.title || '').toLowerCase().includes(q) || (j.work_type || '').toLowerCase().includes(q);
  });

  return (
    <div className="space-y-6">
      <div>
        <h1 className="font-display text-2xl font-bold text-stone-900">
          {isFarmer ? 'Manage Farm Jobs & Applicants' : 'Open Farm Jobs'}
        </h1>
        <p className="text-sm text-stone-500">
          {isFarmer ? 'Post new work requirements and review incoming worker applications.' : 'Search local agricultural work and apply in one click.'}
        </p>
      </div>

      {isFarmer && (
        <form onSubmit={handleCreateJob} className="bg-white border border-stone-200 rounded-2xl p-5 grid grid-cols-1 md:grid-cols-5 gap-3 items-end">
          <div className="md:col-span-2">
            <label className="block text-xs font-semibold text-stone-600 mb-1">Job Title</label>
            <input
              required
              value={newJob.title}
              onChange={(e) => setNewJob({ ...newJob, title: e.target.value })}
              placeholder="Onion Harvesting"
              className="w-full px-3 py-2 border border-stone-200 rounded-xl text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-stone-600 mb-1">Work Type</label>
            <input
              required
              value={newJob.work_type}
              onChange={(e) => setNewJob({ ...newJob, work_type: e.target.value })}
              className="w-full px-3 py-2 border border-stone-200 rounded-xl text-sm"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-stone-600 mb-1">Wage (₹/day)</label>
            <input
              type="number"
              required
              value={newJob.wage_per_day}
              onChange={(e) => setNewJob({ ...newJob, wage_per_day: Number(e.target.value) })}
              className="w-full px-3 py-2 border border-stone-200 rounded-xl text-sm"
            />
          </div>
          <button
            type="submit"
            className="py-2 px-4 bg-emerald-700 hover:bg-emerald-800 text-white rounded-xl text-sm font-semibold flex items-center justify-center gap-1.5"
          >
            <Plus className="w-4 h-4" />
            <span>Post Job</span>
          </button>
        </form>
      )}

      <div className="relative max-w-md">
        <Search className="w-4 h-4 text-stone-400 absolute left-3.5 top-3" />
        <input
          type="search"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Filter jobs by title or work type..."
          className="w-full pl-10 pr-4 py-2.5 bg-white border border-stone-200 rounded-xl text-sm"
        />
      </div>

      {loading ? (
        <div className="h-40 bg-stone-200/60 animate-pulse rounded-2xl" />
      ) : filtered.length === 0 ? (
        <div className="bg-white border border-dashed border-stone-300 rounded-2xl p-10 text-center text-sm text-stone-500">
          No jobs found.
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {filtered.map((job) => (
            <div key={job.id} className="bg-white border border-stone-200 rounded-2xl p-5 flex flex-col justify-between gap-4">
              <div>
                <div className="flex items-center justify-between gap-2 mb-1">
                  <span className="px-2.5 py-0.5 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700">
                    {job.work_type || 'Farm Work'}
                  </span>
                  <span className="text-sm font-bold text-stone-900">₹{job.wage_per_day}/day</span>
                </div>
                <h2 className="font-display font-bold text-lg text-stone-900">{job.title}</h2>
                <p className="text-xs text-stone-500 mt-1">Workers needed: {job.workers_required ?? 1}</p>
              </div>

              {isFarmer ? (
                <button
                  onClick={() => viewApplications(job.id)}
                  className="py-2 border border-stone-200 hover:bg-stone-50 rounded-xl text-sm font-semibold text-stone-700"
                >
                  View Applications
                </button>
              ) : (
                <button
                  onClick={() => handleApply(job.id)}
                  className="py-2 bg-emerald-700 hover:bg-emerald-800 text-white rounded-xl text-sm font-semibold"
                >
                  Apply Now
                </button>
              )}
            </div>
          ))}
        </div>
      )}

      {isFarmer && selectedJobId && (
        <div className="bg-white border border-stone-200 rounded-2xl p-6 space-y-3">
          <h3 className="font-display font-bold text-stone-900 flex items-center gap-2">
            <Briefcase className="w-4 h-4 text-emerald-700" />
            <span>Applicants for Selected Job</span>
          </h3>
          {jobApps.length === 0 ? (
            <p className="text-sm text-stone-500">No applications received yet.</p>
          ) : (
            <div className="divide-y divide-stone-100">
              {jobApps.map((app) => (
                <div key={app.id} className="py-3 flex items-center justify-between gap-4">
                  <div>
                    <div className="text-sm font-semibold text-stone-900">{app.labour_name || 'Applicant'}</div>
                    <div className="text-xs text-stone-500">Status: {app.status}</div>
                  </div>
                  {app.status === 'pending' && (
                    <div className="flex gap-2">
                      <button
                        onClick={() => handleDecision(app.id, 'accept')}
                        className="p-2 rounded-lg bg-emerald-50 text-emerald-700 hover:bg-emerald-100"
                        title="Accept"
                      >
                        <Check className="w-4 h-4" />
                      </button>
                      <button
                        onClick={() => handleDecision(app.id, 'reject')}
                        className="p-2 rounded-lg bg-rose-50 text-rose-700 hover:bg-rose-100"
                        title="Reject"
                      >
                        <X className="w-4 h-4" />
                      </button>
                    </div>
                  )}
                </div>
              ))}
            </div>
          )}
        </div>
      )}

      {!isFarmer && applications.length > 0 && (
        <div className="bg-white border border-stone-200 rounded-2xl p-6">
          <h3 className="font-display font-bold text-stone-900 mb-3">My Applications</h3>
          <div className="divide-y divide-stone-100">
            {applications.map((a) => (
              <div key={a.id} className="py-2.5 flex items-center justify-between text-sm">
                <span className="font-medium text-stone-800">{a.job?.title || 'Farm Job'}</span>
                <span className="px-2.5 py-0.5 rounded-full text-xs font-semibold bg-stone-100 text-stone-700 capitalize">
                  {a.status}
                </span>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
