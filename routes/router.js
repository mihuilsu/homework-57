const url = require('url');
const handleGetRequest = require('../handlers/getHandler');
const handlePostRequest = require('../handlers/postHandler');
const { handleError } = require('../utils/errorHandler');

/**
 * Main router that handles all incoming requests
 */
function router(req, res) {
  const parsedUrl = url.parse(req.url, true);
  const pathname = parsedUrl.pathname;
  const method = req.method.toUpperCase();
  
  console.log(`${method} ${pathname}`);
  
  let handled = false;
  
  try {
    // Route based on HTTP method
    if (method === 'GET') {
      handled = handleGetRequest(req, res, pathname);
    } else if (method === 'POST') {
      handled = handlePostRequest(req, res, pathname);
    } else {
      // Method not allowed
      handleError(res, 405, 'Method Not Allowed', `Method ${method} is not allowed`);
      return;
    }
    
    // If no handler matched the route, return 404
    if (!handled) {
      handleError(res, 404, 'Not Found', 'The requested page does not exist');
    }
    
  } catch (error) {
    console.error('Router error:', error);
    handleError(res, 500, 'Internal Server Error', 'An unexpected error occurred');
  }
}

module.exports = router;
