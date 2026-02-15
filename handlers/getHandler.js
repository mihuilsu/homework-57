const { sendHTMLResponse } = require('../utils/responseHelper');
const { 
  generateHomePage, 
  generateAboutPage, 
  generateContactPage 
} = require('../utils/htmlGenerator');

/**
 * Handle GET requests for static pages
 */
function handleGetRequest(req, res, pathname) {
  let html;
  
  switch (pathname) {
    case '/':
      html = generateHomePage();
      break;
    case '/about':
      html = generateAboutPage();
      break;
    case '/contact':
      html = generateContactPage();
      break;
    default:
      return false; // Route not found
  }
  
  sendHTMLResponse(res, 200, html);
  return true; // Route handled
}

module.exports = handleGetRequest;
