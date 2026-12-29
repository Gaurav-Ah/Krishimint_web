import React, { useState } from 'react';
import { ExternalLink, Landmark } from 'lucide-react';

const SCHEMES = [
  {
    id: 'pm-kisan',
    title: 'PM-KISAN (Pradhan Mantri Kisan Samman Nidhi)',
    category: 'Income Support',
    description: 'Direct income support of ₹6,000 per year in three equal installments of ₹2,000 to eligible landholding farmer families.',
    url: 'https://pmkisan.gov.in'
  },
  {
    id: 'pmfby',
    title: 'PMFBY (Pradhan Mantri Fasal Bima Yojana)',
    category: 'Crop Insurance',
    description: 'Comprehensive crop insurance against natural calamities with subsidized farmer premiums (2% Kharif, 1.5% Rabi).',
    url: 'https://pmfby.gov.in'
  },
  {
    id: 'kcc',
    title: 'Kisan Credit Card (KCC)',
    category: 'Credit & Loans',
    description: 'Short-term institutional crop credit up to ₹3 lakh at effective 4% annual interest with prompt repayment incentive.',
    url: 'https://agricoop.gov.in'
  },
  {
    id: 'shc',
    title: 'Soil Health Card (SHC) Scheme',
    category: 'Soil & Inputs',
    description: 'Free 12-parameter soil nutrient testing and crop-wise fertilizer dosage recommendations via Krishi Vigyan Kendras.',
    url: 'https://soilhealth.dac.gov.in'
  },
  {
    id: 'enam',
    title: 'e-NAM (National Agriculture Market)',
    category: 'Market Access',
    description: 'Pan-India electronic trading portal connecting APMC mandis for transparent online bidding and direct bank settlement.',
    url: 'https://enam.gov.in'
  }
];

export default function SchemesPage() {
  const [filter, setFilter] = useState('');
  const items = SCHEMES.filter(
    (s) =>
      !filter.trim() ||
      s.title.toLowerCase().includes(filter.toLowerCase()) ||
      s.category.toLowerCase().includes(filter.toLowerCase())
  );

  return (
    <div className="space-y-6">
      <div>
        <h1 className="font-display text-2xl font-bold text-stone-900">Government Agricultural Schemes</h1>
        <p className="text-sm text-stone-500">Official Government of India portals · Last verified: December 2026.</p>
      </div>

      <input
        type="search"
        value={filter}
        onChange={(e) => setFilter(e.target.value)}
        placeholder="Filter schemes by name or category..."
        className="w-full max-w-md px-4 py-2.5 bg-white border border-stone-200 rounded-xl text-sm"
      />

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {items.map((scheme) => (
          <article key={scheme.id} className="bg-white border border-stone-200 rounded-2xl p-5 flex flex-col justify-between gap-4">
            <div>
              <div className="flex items-center justify-between mb-2">
                <span className="px-2.5 py-0.5 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700">
                  {scheme.category}
                </span>
                <Landmark className="w-4 h-4 text-stone-400" />
              </div>
              <h2 className="font-display font-bold text-lg text-stone-900">{scheme.title}</h2>
              <p className="text-sm text-stone-600 mt-1.5">{scheme.description}</p>
            </div>
            <a
              href={scheme.url}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center gap-1.5 text-sm font-semibold text-emerald-700 hover:underline"
            >
              <span>Visit Official Portal</span>
              <ExternalLink className="w-3.5 h-3.5" />
            </a>
          </article>
        ))}
      </div>
    </div>
  );
}
