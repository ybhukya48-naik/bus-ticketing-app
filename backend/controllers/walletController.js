const walletService = require('../services/walletService');

async function getWalletBalance(req, res, next) {
  try {
    const wallet = await walletService.walletBalance(req.user.id);
    res.json(wallet);
  } catch (error) {
    next(error);
  }
}

async function getWalletHistory(req, res, next) {
  try {
    const history = await walletService.walletHistory(req.user.id);
    res.json({ history });
  } catch (error) {
    next(error);
  }
}

async function transferWalletCredits(req, res, next) {
  try {
    const result = await walletService.transferCredits({ ...req.body, userId: req.user.id });
    res.json(result);
  } catch (error) {
    next(error);
  }
}

async function addWalletMoney(req, res, next) {
  try {
    const wallet = await walletService.addMoney({
      userId: req.user.id,
      amount: Number(req.body.amount || 0),
    });
    res.json(wallet);
  } catch (error) {
    next(error);
  }
}

module.exports = {
  getWalletBalance,
  getWalletHistory,
  transferWalletCredits,
  addWalletMoney,
};
