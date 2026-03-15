const accountSid = process.env.TWILIO_ACCOUNT_SID;
const authToken = process.env.TWILIO_AUTH_TOKEN;
const fromNumber = process.env.TWILIO_PHONE_NUMBER;
const msg91AuthKey = process.env.MSG91_AUTH_KEY;
const msg91SenderId = process.env.MSG91_SENDER_ID || 'BUSAPP';
const fast2smsApiKey = process.env.FAST2SMS_API_KEY;

let twilioClient;

function getTwilioClient() {
  if (!accountSid || !authToken || !fromNumber) {
    return null;
  }
  if (twilioClient) {
    return twilioClient;
  }
  // Lazy require keeps local setup working even if Twilio is not configured yet.
  // eslint-disable-next-line global-require
  twilioClient = require('twilio')(accountSid, authToken);
  return twilioClient;
}

async function sendOtpSms(phoneNumber, otpCode) {
  const body = `Your BussApp OTP is ${otpCode}. It is valid for 2 minutes.`;

  const provider = (process.env.SMS_PROVIDER || '').toLowerCase();
  if (provider === 'msg91') {
    if (!msg91AuthKey) {
      throw new Error('MSG91 is selected but MSG91_AUTH_KEY is missing');
    }
    await fetch('https://control.msg91.com/api/v5/otp', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        authkey: msg91AuthKey,
      },
      body: JSON.stringify({
        mobile: phoneNumber.replace('+', ''),
        otp: otpCode,
        sender: msg91SenderId,
        otp_expiry: 2,
      }),
    });
    return;
  }

  if (provider === 'fast2sms') {
    if (!fast2smsApiKey) {
      throw new Error('Fast2SMS is selected but FAST2SMS_API_KEY is missing');
    }
    const encoded = new URLSearchParams({
      route: 'q',
      message: body,
      language: 'english',
      numbers: phoneNumber.replace('+91', '').replace('+', ''),
    }).toString();

    await fetch('https://www.fast2sms.com/dev/bulkV2', {
      method: 'POST',
      headers: {
        authorization: fast2smsApiKey,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: encoded,
    });
    return;
  }

  const client = getTwilioClient();
  if (!client) {
    throw new Error('SMS provider is not configured. Set SMS_PROVIDER and provider credentials for real OTP delivery.');
  }

  await client.messages.create({
    from: fromNumber,
    to: phoneNumber,
    body,
  });
}

module.exports = { sendOtpSms };
