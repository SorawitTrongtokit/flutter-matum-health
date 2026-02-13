// Supabase Edge Function: volunteer-login
// Handles rate-limited volunteer authentication
// Deploy: supabase functions deploy volunteer-login

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { serve } from 'https://deno.land/std@0.177.0/http/server.ts'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

const MAX_ATTEMPTS_IP = 10
const MAX_ATTEMPTS_ID = 5
const LOCKOUT_MINUTES = 15

interface RateLimitResult {
  allowed: boolean
  remainingTime?: number
}

async function checkRateLimit(
  client: any,
  key: string,
  maxAttempts: number
): Promise<RateLimitResult> {
  const { data } = await client
    .from('rate_limits')
    .select('*')
    .eq('key', key)
    .maybeSingle()

  if (!data) return { allowed: true }

  if (data.locked_until) {
    const lockTime = new Date(data.locked_until)
    if (lockTime > new Date()) {
      const remaining = Math.ceil((lockTime.getTime() - Date.now()) / 60000)
      return { allowed: false, remainingTime: remaining }
    }
    // Lock expired, clear it
    await client.from('rate_limits').delete().eq('key', key)
    return { allowed: true }
  }

  if (data.attempts >= maxAttempts) {
    // Lock the key
    const lockUntil = new Date(Date.now() + LOCKOUT_MINUTES * 60 * 1000).toISOString()
    await client.from('rate_limits').update({ locked_until: lockUntil }).eq('key', key)
    return { allowed: false, remainingTime: LOCKOUT_MINUTES }
  }

  return { allowed: true }
}

async function recordFailedAttempt(
  client: any,
  key: string,
  maxAttempts: number
): Promise<{ locked: boolean; attemptsLeft: number }> {
  const { data } = await client
    .from('rate_limits')
    .select('attempts')
    .eq('key', key)
    .maybeSingle()

  const newAttempts = (data?.attempts || 0) + 1

  await client.from('rate_limits').upsert({
    key,
    attempts: newAttempts,
    locked_until: newAttempts >= maxAttempts
      ? new Date(Date.now() + LOCKOUT_MINUTES * 60 * 1000).toISOString()
      : null,
  })

  return {
    locked: newAttempts >= maxAttempts,
    attemptsLeft: Math.max(0, maxAttempts - newAttempts),
  }
}

async function clearAttempts(client: any, key: string) {
  await client.from('rate_limits').delete().eq('key', key)
}

serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { national_id, phone } = await req.json()

    const supabaseUrl = Deno.env.get('SUPABASE_URL')!
    const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY')!
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!

    const serviceClient = createClient(supabaseUrl, supabaseServiceKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    })

    // Validate input
    if (!national_id || !phone) {
      return new Response(
        JSON.stringify({ error: 'กรุณากรอกเลขบัตรประชาชนและเบอร์โทรศัพท์' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const cleanNationalId = national_id.replace(/[\s-]/g, '')
    const cleanPhone = phone.replace(/[\s-]/g, '').replace(/^\+66/, '0').replace(/^66/, '0')

    // Rate limit checks
    const ipKey = `mobile:${cleanNationalId.slice(0, 4)}`
    const nationalIdKey = `id:${cleanNationalId}`

    const ipCheck = await checkRateLimit(serviceClient, ipKey, MAX_ATTEMPTS_IP)
    if (!ipCheck.allowed) {
      return new Response(
        JSON.stringify({ error: `พยายามเข้าสู่ระบบมากเกินไป กรุณารอ ${ipCheck.remainingTime} นาที` }),
        { status: 429, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    const idCheck = await checkRateLimit(serviceClient, nationalIdKey, MAX_ATTEMPTS_ID)
    if (!idCheck.allowed) {
      return new Response(
        JSON.stringify({ error: `เลขบัตรนี้ถูกล็อค กรุณารอ ${idCheck.remainingTime} นาที` }),
        { status: 429, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Validate formats
    if (!/^\d{13}$/.test(cleanNationalId)) {
      await recordFailedAttempt(serviceClient, ipKey, MAX_ATTEMPTS_IP)
      return new Response(
        JSON.stringify({ error: 'เลขบัตรประชาชนต้องเป็นตัวเลข 13 หลัก' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    if (!/^0\d{9}$/.test(cleanPhone)) {
      await recordFailedAttempt(serviceClient, ipKey, MAX_ATTEMPTS_IP)
      return new Response(
        JSON.stringify({ error: 'เบอร์โทรศัพท์ต้องเป็นตัวเลข 10 หลัก เริ่มต้นด้วย 0' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Query volunteer
    const { data: volunteer, error: queryError } = await serviceClient
      .from('volunteers')
      .select('*')
      .eq('national_id', cleanNationalId)
      .single()

    if (queryError || !volunteer) {
      await recordFailedAttempt(serviceClient, ipKey, MAX_ATTEMPTS_IP)
      await recordFailedAttempt(serviceClient, nationalIdKey, MAX_ATTEMPTS_ID)
      return new Response(
        JSON.stringify({ error: 'ไม่พบข้อมูลอาสาสมัครในระบบ กรุณาติดต่อ รพ.สต.' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Verify phone
    const volunteerPhone = (volunteer.phone || '')
      .replace(/[\s-]/g, '')
      .replace(/^\+66/, '0')
      .replace(/^66/, '0')

    if (volunteerPhone !== cleanPhone) {
      const result = await recordFailedAttempt(serviceClient, nationalIdKey, MAX_ATTEMPTS_ID)
      return new Response(
        JSON.stringify({
          error: result.locked
            ? 'เลขบัตรนี้ถูกล็อค 15 นาที เนื่องจากกรอกผิดหลายครั้ง'
            : `เบอร์โทรศัพท์ไม่ตรงกับข้อมูลในระบบ (เหลือ ${result.attemptsLeft} ครั้ง)`,
        }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    // Clear rate limits on success
    await clearAttempts(serviceClient, ipKey)
    await clearAttempts(serviceClient, nationalIdKey)

    // Create or sign in Supabase Auth user
    const email = `${cleanNationalId}@volunteer.anamai.local`
    const password = `volunteer_${cleanNationalId}_${cleanPhone}`

    let session = null

    if (volunteer.auth_user_id) {
      // Existing auth user — sign in
      const authClient = createClient(supabaseUrl, supabaseAnonKey)
      const { data: authData, error: signInError } = await authClient.auth.signInWithPassword({
        email,
        password,
      })

      if (signInError || !authData.session) {
        return new Response(
          JSON.stringify({ error: 'เกิดข้อผิดพลาดในการเข้าสู่ระบบ กรุณาลองใหม่' }),
          { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }
      session = authData.session
    } else {
      // Create new auth user
      const { data: newUser, error: createError } = await serviceClient.auth.admin.createUser({
        email,
        password,
        email_confirm: true,
      })

      if (createError) {
        return new Response(
          JSON.stringify({ error: 'ไม่สามารถสร้างบัญชีได้ กรุณาติดต่อ รพ.สต.' }),
          { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }

      // Link auth user to volunteer
      await serviceClient
        .from('volunteers')
        .update({ auth_user_id: newUser.user.id })
        .eq('id', volunteer.id)

      // Sign in
      const authClient = createClient(supabaseUrl, supabaseAnonKey)
      const { data: authData, error: signInError } = await authClient.auth.signInWithPassword({
        email,
        password,
      })

      if (signInError || !authData.session) {
        return new Response(
          JSON.stringify({ error: 'เกิดข้อผิดพลาด กรุณาลองใหม่อีกครั้ง' }),
          { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
        )
      }
      session = authData.session
    }

    return new Response(
      JSON.stringify({
        success: true,
        volunteer: {
          id: volunteer.id,
          national_id: volunteer.national_id,
          name: volunteer.name,
          phone: volunteer.phone,
        },
        access_token: session.access_token,
        refresh_token: session.refresh_token,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )
  } catch (error) {
    console.error('Volunteer login error:', error)
    return new Response(
      JSON.stringify({ error: 'เกิดข้อผิดพลาด กรุณาลองใหม่' }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )
  }
})
