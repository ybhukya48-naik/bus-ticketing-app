const paymentService = require('../services/paymentService');

async function initiatePayment(req, res, next) {
  try {
    const result = await paymentService.initiateUpiPayment(req.body);
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function verifyPayment(req, res, next) {
  try {
    const result = await paymentService.verifyPayment({
      bookingId: req.body.bookingId,
      paymentStatus: req.body.paymentStatus,
      providerPaymentId: req.body.providerPaymentId,
      providerOrderId: req.body.providerOrderId,
    });
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function razorpayWebhook(req, res, next) {
  try {
    const signature = req.headers['x-razorpay-signature'];
    const rawBody = req.body;
    const isValid = paymentService.verifyRazorpayWebhookSignature(rawBody, signature);

    if (!isValid) {
      return res.status(401).json({ message: 'Invalid webhook signature' });
    }

    const event = JSON.parse(rawBody.toString('utf8'));
    const result = await paymentService.processWebhookEvent(event);
    return res.json({ acknowledged: true, result });
  } catch (error) {
    return next(error);
  }
}

module.exports = { initiatePayment, verifyPayment, razorpayWebhook };
