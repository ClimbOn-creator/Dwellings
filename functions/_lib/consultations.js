import { authenticatedUser, json, serviceRequest } from './security.js';

export const followUp = Object.freeze({ duration_minutes: 60, currency: 'CAD', price: null, payments_enabled: false });
export async function identity(request, env) {
  const user = await authenticatedUser(request, env);
  if (!user.email || !user.email_confirmed_at || user.is_anonymous) throw json({ error: 'Verify your email before booking.' }, 403);
  return user;
}
export async function rpc(env, name, body = {}) {
  const r = await serviceRequest(env, `rpc/${name}`, { method: 'POST', body: JSON.stringify(body) });
  if (!r.ok) throw json({ error: name === 'pact_reserve_introduction' ? 'Your introduction is already reserved or needs review. Refresh your consultation status.' : 'Consultation records are unavailable. Please try again.' }, name === 'pact_reserve_introduction' ? 409 : 503);
  return r.status === 204 ? null : r.json();
}
export async function cal(env, path, { version = '2026-02-25', ...options } = {}) {
  const r = await fetch(`https://api.cal.com/v2/${path}`, {
    ...options, headers: { authorization: `Bearer ${env.CAL_API_KEY}`, 'cal-api-version': version, 'content-type': 'application/json' },
    signal: AbortSignal.timeout(15000),
  });
  if (!r.ok) throw json({ error: 'The calendar is unavailable. Please refresh your consultation status before trying again.' }, 502);
  const body = await r.json();
  if (body.status !== 'success' || !body.data) throw json({ error: 'The calendar response needs review.' }, 502);
  return body.data;
}
export async function ready(env) {
  if (env.CONSULTATION_BOOKING_ENABLED !== 'true' || !env.CAL_API_KEY || !/^[1-9]\d*$/.test(env.CAL_INTRO_EVENT_TYPE_ID || '') || !env.SUPABASE_SERVICE_ROLE_KEY) return false;
  const event = await cal(env, `event-types/${env.CAL_INTRO_EVENT_TYPE_ID}`, { version: '2026-06-12' });
  // A hidden link is not an access control. External requests MUST require host
  // approval; only our verified-account reservation flow auto-confirms them.
  return event.lengthInMinutes === 30 && event.confirmationPolicy?.type === 'always' && event.confirmationPolicy?.disabled === false;
}
export const clientArgs = user => ({ p_user_id: user.id, p_email: user.email });
export const staff = user => user.app_metadata?.consultation_staff === true;
export async function record(env, session, booking, status) {
  if (booking.uid !== session.cal_uid || Number(booking.eventTypeId ?? booking.eventType?.id) !== Number(env.CAL_INTRO_EVENT_TYPE_ID)) throw json({ error: 'The booking needs staff review.' }, 409);
  return rpc(env, 'pact_record_consultation', { p_id: session.id, p_status: status, p_cal_uid: booking.uid, p_start: booking.start });
}
export async function status(env, user) {
  let result = await rpc(env, 'pact_consultation_status', clientArgs(user));
  for (const session of result.sessions || []) {
    if (!session.cal_uid || !['requested', 'confirmed'].includes(session.status) || !env.CAL_API_KEY) continue;
    await reconcile(env, session);
  }
  result = await rpc(env, 'pact_consultation_status', clientArgs(user));
  // Provider identifiers stay on the server.
  result.sessions = (result.sessions || []).map(({ cal_uid, ...session }) => session);
  return result;
}
export async function reconcile(env, session) {
  let booking = await cal(env, `bookings/${encodeURIComponent(session.cal_uid)}`);
  for (let hop = 0; booking.rescheduledToUid && hop < 8; hop++) {
    if (booking.uid !== session.cal_uid || Number(booking.eventTypeId ?? booking.eventType?.id) !== Number(env.CAL_INTRO_EVENT_TYPE_ID)) throw json({ error: 'Reschedule needs staff review.' }, 409);
    const next = await cal(env, `bookings/${encodeURIComponent(booking.rescheduledToUid)}`);
    if (next.uid !== booking.rescheduledToUid || Number(next.eventTypeId ?? next.eventType?.id) !== Number(env.CAL_INTRO_EVENT_TYPE_ID)) throw json({ error: 'Reschedule needs staff review.' }, 409);
    await rpc(env, 'pact_reschedule_consultation', { p_id: session.id, p_old_uid: booking.uid, p_new_uid: next.uid, p_start: next.start });
    session = { ...session, cal_uid: next.uid };
    booking = next;
  }
  if (booking.rescheduledToUid) throw json({ error: 'Reschedule needs staff review.' }, 409);
  if (booking.status === 'cancelled' && !booking.rescheduled) await record(env, session, booking, 'cancelled');
  else if (booking.status === 'accepted') await record(env, session, booking, 'confirmed');
  return booking;
}
export function failure(error) {
  return error instanceof Response ? error : json({ error: 'Consultation booking is temporarily unavailable. Please try again.' }, 503);
}
