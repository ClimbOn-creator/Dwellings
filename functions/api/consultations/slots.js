import { json } from '../../_lib/security.js';
import { identity, ready, cal, rpc, clientArgs, failure } from '../../_lib/consultations.js';
export async function onRequestGet({ request, env }) {
  try {
    const user = await identity(request, env);
    if (!await ready(env)) return json({ error: 'Appointments are being prepared. Please check back shortly.' }, 503);
    const client = await rpc(env, 'pact_consultation_status', clientArgs(user));
    if (client.state !== 'available') return json({ error: 'Your introduction is already reserved or used.' }, 409);
    const params = new URL(request.url).searchParams;
    const start = new Date(params.get('start')), end = new Date(params.get('end'));
    if (!Number.isFinite(+start) || !Number.isFinite(+end) || end <= start || end - start > 8 * 86400000 || start < Date.now() - 86400000 || end > Date.now() + 180 * 86400000) return json({ error: 'Choose a date within the next six months.' }, 400);
    const query = new URLSearchParams({ eventTypeId: env.CAL_INTRO_EVENT_TYPE_ID, start: start.toISOString(), end: end.toISOString(), timeZone: 'UTC', format: 'range', duration: '30' });
    const days = await cal(env, `slots?${query}`, { version: '2024-09-04' });
    const slots = Object.values(days).flat().map(s => typeof s === 'string' ? s : s.start).filter(s => typeof s === 'string' && Number.isFinite(Date.parse(s)) && Date.parse(s) > Date.now());
    return json({ slots: [...new Set(slots)].sort() });
  } catch (error) { return failure(error); }
}
