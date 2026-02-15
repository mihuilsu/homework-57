const { generateErrorPage, generate404Page } = require('./htmlGenerator');

/**
 * Handle HTTP errors and send appropriate responses
 */
function handleError(res, statusCode, statusMessage, errorMessage) {
  let html;
  
  if (statusCode === 404) {
    html = generate404Page();
  } else {
    html = generateErrorPage(statusCode, errorMessage);
  }
  
  const buffer = Buffer.from(html, 'utf8');
  
  res.writeHead(statusCode, statusMessage, {
    'Content-Type': 'text/html; charset=utf-8',
    'Content-Length': buffer.length,
    'X-Content-Type-Options': 'nosniff'
  });
  
  res.end(html);
}

module.exports = {
  handleError
};
