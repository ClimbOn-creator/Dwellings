import { json } from '../../_lib/security.js';
import { identity, ready, status, staff, followUp, failure } from '../../_lib/consultations.js';
export async function onRequestGet({ request, env }) {
  try {
    const user = await identity(request, env);
    if (!env.SUPABASE_SERVICE_ROLE_KEY) return json({ state: 'setup', available: false, is_staff: false, follow_up: followUp });
    return json({ ...await status(env, user), available: await ready(env), is_staff: staff(user), follow_up: followUp });
  } catch (error) { return failure(error); }
}
