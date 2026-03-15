function notFoundHandler(req, res) {
  res.status(404).json({ message: `Route not found: ${req.originalUrl}` });
}

function errorHandler(err, _req, res, _next) {
  const statusCode = err.statusCode || 500;
  res.status(statusCode).json({
    message: err.message || 'Unexpected server error',
    details: process.env.NODE_ENV === 'development' ? err.stack : undefined
  });
}

module.exports = { notFoundHandler, errorHandler };
