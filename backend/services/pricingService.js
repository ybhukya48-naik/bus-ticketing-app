function calculateFareBreakdown({ seatCount, seatFare, couponDiscount = 0, isTgsrtc = false }) {
  const baseFare = Number(seatCount) * Number(seatFare);

  // Kept deliberately lower than common aggregators for competitive pricing.
  const platformFeeRate = isTgsrtc ? 0.008 : 0.012;
  const commissionRate = isTgsrtc ? 0.015 : 0.02;
  const tacRate = 0.004;

  const platformFee = Number((baseFare * platformFeeRate).toFixed(2));
  const commissionAmount = Number((baseFare * commissionRate).toFixed(2));
  const tacAmount = Number((baseFare * tacRate).toFixed(2));
  const gstAmount = Number(((platformFee + commissionAmount) * 0.18).toFixed(2));
  const discountAmount = Number(Math.max(0, couponDiscount).toFixed(2));

  const totalFare = Number((baseFare + platformFee + commissionAmount + tacAmount + gstAmount - discountAmount).toFixed(2));
  const operatorPayout = Number((baseFare - commissionAmount).toFixed(2));

  return {
    baseFare,
    platformFee,
    commissionAmount,
    tacAmount,
    gstAmount,
    discountAmount,
    totalFare,
    operatorPayout,
  };
}

module.exports = { calculateFareBreakdown };
