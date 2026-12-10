// TC-13 (RNF-R-1): 10 VU por 10 min y estrés con 50 VU, sobre 150 ofertas sintéticas.
import http from 'k6/http';
import { check } from 'k6';

export const options = {
  scenarios: {
    carga: { executor: 'constant-vus', vus: 10, duration: '10m', tags: { fase: 'carga' } },
    estres: { executor: 'constant-vus', vus: 50, duration: '2m', startTime: '10m', tags: { fase: 'estres' } },
  },
  thresholds: {
    'http_req_duration{fase:carga}': ['p(95)<400'],
    'http_req_duration{fase:estres}': ['p(95)<4000'],
    'http_req_failed{fase:carga}': ['rate<0.01'],
    'http_req_failed{fase:estres}': ['rate<0.01'],
  },
  summaryTrendStats: ['min', 'med', 'p(90)', 'p(95)', 'p(99)', 'max'],
};

export default function () {
  // Punto al azar dentro del área urbana sembrada; radio 5 km (RB-8).
  const body = JSON.stringify({ lat: -36.88 + Math.random() * 0.12, lon: -73.13 + Math.random() * 0.15, radio_km: 5 });
  const r = http.post('http://127.0.0.1:8000/ofertas/cercanas', body, { headers: { 'Content-Type': 'application/json' } });
  check(r, { '200': (x) => x.status === 200 });
}
