const otpMap = new Map();

function saveOtp(phone, otp) {
  otpMap.set(phone, { otp, createdAt: Date.now() });
}

function verifyOtp(phone, otp) {
  const record = otpMap.get(phone);
  if (!record) {
    return false;
  }

  const isExpired = Date.now() - record.createdAt > 5 * 60 * 1000;
  if (isExpired) {
    otpMap.delete(phone);
    return false;
  }

  const isValid = record.otp === otp;
  if (isValid) {
    otpMap.delete(phone);
  }

  return isValid;
}

module.exports = { saveOtp, verifyOtp };
