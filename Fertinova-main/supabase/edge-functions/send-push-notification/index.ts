import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { SignJWT } from 'https://esm.sh/jose@5.9.6'

// FCM Configuration - Service Account JSON from Supabase Secrets
const SERVICE_ACCOUNT_JSON = JSON.parse(Deno.env.get('FIREBASE_SERVICE_ACCOUNT') || '{}')
const FCM_ENDPOINT = `https://fcm.googleapis.com/v1/projects/${SERVICE_ACCOUNT_JSON.project_id}/messages:send`

interface DeviceToken {
  user_id: string
  device_token: string
  platform: string
}

interface Payload {
  title: string
  body: string
  data?: Record<string, any>
}

serve(async (req) => {
  try {
    const { record, type } = await req.json()

    // فقط عند INSERT أو UPDATE في جدول stream_analysis
    if (!record || (type !== 'INSERT' && type !== 'UPDATE')) {
      return new Response('OK', { status: 200 })
    }

    console.log('📨 Received webhook:', type, record)

    // إنشاء عميل Supabase
    const supabaseUrl = 'https://nswanmpgssxxwmtghrws.supabase.co'
    const supabaseKey = 'sb_publishable_FDZB6IwT10PNzGffQMBgSQ_KS-sTG33'
    const supabase = createClient(supabaseUrl, supabaseKey)

    // الحصول على جميع device tokens
    const { data: tokens, error: tokensError } = await supabase
      .from('device_tokens')
      .select('device_token, platform')
      .eq('is_active', true)

    if (tokensError) {
      console.error('❌ Error fetching tokens:', tokensError)
      return new Response(JSON.stringify({ error: 'Failed to fetch tokens' }), {
        status: 500,
      })
    }

    if (!tokens || tokens.length === 0) {
      console.log('⚠️ No active device tokens found')
      return new Response('OK', { status: 200 })
    }

    // إعداد بيانات الإشعار
    const notificationPayload: Payload = {
      title: 'FertiNova Alert',
      body: `New message: ${record.content || 'Check the app'}`,
      data: {
        message_id: record.id,
        is_alert: record.is_alert,
        timestamp: new Date().toISOString(),
      },
    }

    // إرسال الإشعار لكل device token
    const sendPromises = tokens.map(async (token: DeviceToken) => {
      return await sendFCMNotification(token.device_token, notificationPayload)
    })

    await Promise.all(sendPromises)

    console.log(`✅ Sent notifications to ${tokens.length} devices`)
    return new Response(JSON.stringify({ success: true }), { status: 200 })
  } catch (error) {
    console.error('❌ Error in edge function:', error)
    return new Response(JSON.stringify({ error: error.message }), { status: 500 })
  }
})

async function getAccessToken(): Promise<string> {
  const privateKey = await crypto.subtle.importKey(
    'pkcs8',
    base64ToArrayBuffer(SERVICE_ACCOUNT_JSON.private_key),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign']
  )

  const now = Math.floor(Date.now() / 1000)
  const jwt = await new SignJWT({
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
  })
    .setProtectedHeader({ alg: 'RS256' })
    .setIssuedAt(now)
    .setExpirationTime(now + 3600)
    .setIssuer(SERVICE_ACCOUNT_JSON.client_email)
    .setAudience(SERVICE_ACCOUNT_JSON.token_uri)
    .sign(privateKey)

  const response = await fetch(SERVICE_ACCOUNT_JSON.token_uri, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: jwt,
    }),
  })

  const data = await response.json()
  return data.access_token
}

function base64ToArrayBuffer(base64: string): ArrayBuffer {
  const binaryString = atob(base64)
  const bytes = new Uint8Array(binaryString.length)
  for (let i = 0; i < binaryString.length; i++) {
    bytes[i] = binaryString.charCodeAt(i)
  }
  return bytes.buffer
}

async function sendFCMNotification(
  deviceToken: string,
  payload: Payload
): Promise<void> {
  try {
    const accessToken = await getAccessToken()

    const notification = {
      message: {
        token: deviceToken,
        notification: {
          title: payload.title,
          body: payload.body,
        },
        data: payload.data,
      },
    }

    const response = await fetch(FCM_ENDPOINT, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${accessToken}`,
      },
      body: JSON.stringify(notification),
    })

    if (!response.ok) {
      console.error(`❌ FCM Error for token ${deviceToken}:`, await response.text())
    } else {
      console.log(`✅ Notification sent to ${deviceToken}`)
    }
  } catch (error) {
    console.error(`❌ Error sending notification to ${deviceToken}:`, error)
  }
}
