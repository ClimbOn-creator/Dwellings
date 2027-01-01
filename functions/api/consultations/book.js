import { json } from '../../_lib/security.js';
import { identity, ready, cal, rpc, clientArgs, failure } from '../../_lib/consultations.js';
export async function onRequestPost({ request, env }) {
  try {
    const user = await identity(request, env);
    if (!await ready(env)) return json({ error: 'Appointments are being prepared. Please check back shortly.' }, 503);
    const body = await request.json().catch(() => null);
    const start = new Date(typeof body?.start === 'string' ? body.start : 'invalid');
    if (!Number.isFinite(+start) || start <= Date.now() || start > Date.now() + 180 * 86400000) return json({ error: 'Choose an available future time.' }, 400);
    // Atomic DB reservation happens BEFORE any provider mutation. A timeout keeps
    // the reservation locked for staff reconciliation; retries cannot duplicate it.
    const id = await rpc(env, 'pact_reserve_introduction', { ...clientArgs(user), p_start: start.toISOString() });
    let booking = await cal(env, 'bookings', { method: 'POST', body: JSON.stringify({
      eventTypeId: Number(env.CAL_INTRO_EVENT_TYPE_ID), start: start.toISOString(), lengthInMinutes: 30,
      attendee: { name: String(user.user_metadata?.full_name || user.email.split('@')[0]).slice(0, 100), email: user.email, timeZone: 'UTC', language: 'en' },
      metadata: { pactSessionId: id },
    }) });
    if (!booking.uid || Number(booking.eventTypeId ?? booking.eventType?.id) !== Number(env.CAL_INTRO_EVENT_TYPE_ID) || !['accepted', 'pending', 'unconfirmed'].includes(booking.status)) throw json({ error: 'The booking needs staff review. Your free session remains reserved.' }, 502);
    await rpc(env, 'pact_record_consultation', { p_id: id, p_cal_uid: booking.uid, p_status: booking.status === 'accepted' ? 'confirmed' : 'requested', p_start: booking.start });
    if (booking.status !== 'accepted') {
      booking = await cal(env, `bookings/${encodeURIComponent(booking.uid)}/confirm`, { method: 'POST' });
      if (booking.status !== 'accepted') return json({ status: 'requested', id }, 202);
      await rpc(env, 'pact_record_consultation', { p_id: id, p_cal_uid: booking.uid, p_status: 'confirmed', p_start: booking.start });
    }
    return json({ status: 'confirmed', id }, 201);
  } catch (error) { return failure(error); }
}
