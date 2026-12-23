import { json } from '../../_lib/security.js';
import { identity, staff, rpc, cal, reconcile, failure } from '../../_lib/consultations.js';
async function authorize(request, env) {
  const user = await identity(request, env);
  if (!staff(user)) throw json({ error: 'Consultation staff access is required.' }, 403);
  return user;
}
export async function onRequestGet({ request, env }) {
  try {
    await authorize(request, env);
    const [sessions, totals] = await Promise.all([rpc(env, 'pact_consultation_staff_list'), rpc(env, 'pact_consultation_totals')]);
    return json({ sessions, totals });
  } catch (error) { return failure(error); }
}
export async function onRequestPost({ request, env }) {
  try {
    const user = await authorize(request, env);
    const body = await request.json().catch(() => null);
    if (body?.action === 'import' && typeof body.cal_uid === 'string' && /^[\w-]{1,200}$/.test(body.cal_uid)) {
      const booking = await cal(env, `bookings/${encodeURIComponent(body.cal_uid)}`);
      if (booking.uid !== body.cal_uid || booking.status !== 'accepted' || Number(booking.eventTypeId ?? booking.eventType?.id) !== Number(env.CAL_INTRO_EVENT_TYPE_ID) || booking.attendees?.length !== 1 || !booking.attendees[0].email) return json({ error: 'Import requires an accepted introduction with one attendee.' }, 409);
      // Recover an accepted appointment whose creation response was interrupted.
      // Match its server-issued reservation AND provider email, never a browser claim.
      if (booking.metadata?.pactSessionId) {
        const sessions = await rpc(env, 'pact_consultation_staff_list');
        const existing = sessions.find(s => s.id === booking.metadata.pactSessionId && s.email === booking.attendees[0].email.toLowerCase());
        if (!existing || !['creating', 'requested', 'confirmed'].includes(existing.status)) return json({ error: 'The existing reservation needs review.' }, 409);
        await rpc(env, 'pact_record_consultation', { p_id: existing.id, p_cal_uid: booking.uid, p_status: 'confirmed', p_start: booking.start, p_actor: user.id });
        return json({ id: existing.id });
      }
      const id = await rpc(env, 'pact_import_consultation', { p_email: booking.attendees[0].email, p_cal_uid: booking.uid, p_start: booking.start, p_actor: user.id });
      return json({ id });
    }
    if (!body || !['completed', 'no_show'].includes(body.status)) return json({ error: 'Choose an attendance result.' }, 400);
    const sessions = await rpc(env, 'pact_consultation_staff_list');
    const session = sessions.find(s => s.id === body.id);
    if (!session?.cal_uid || session.status !== 'confirmed') return json({ error: 'A confirmed consultation is required.' }, 409);
    const booking = await reconcile(env, session);
    if (booking.status !== 'accepted' || Number(booking.eventTypeId ?? booking.eventType?.id) !== Number(env.CAL_INTRO_EVENT_TYPE_ID) || Date.parse(booking.end) > Date.now() || !Number.isFinite(Date.parse(booking.end))) return json({ error: 'Confirm that the consultation has ended before recording attendance.' }, 409);
    // Sync provider start first so a reschedule cannot be marked completed early.
    await rpc(env, 'pact_record_consultation', { p_id: session.id, p_cal_uid: booking.uid, p_status: 'confirmed', p_start: booking.start });
    await rpc(env, 'pact_record_consultation', { p_id: session.id, p_cal_uid: booking.uid, p_status: body.status, p_actor: user.id });
    return json({ ok: true });
  } catch (error) { return failure(error); }
}
