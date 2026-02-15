const http = require('http');
const router = require('./routes/router');
const { handleError } = require('./utils/errorHandler');

const PORT = process.env.PORT || 3000;

const server = http.createServer((req, res) => {
  try {
    router(req, res);
  } catch (error) {
    console.error('Unexpected server error:', error);
    handleError(res, 500, 'Internal Server Error', 'An unexpected error occurred');
  }
});

server.listen(PORT, () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM signal received: closing HTTP server');
  server.close(() => {
    console.log('HTTP server closed');
  });
});
