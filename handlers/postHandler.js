const querystring = require('querystring');
const { sendHTMLResponse } = require('../utils/responseHelper');
const { generateSubmissionPage } = require('../utils/htmlGenerator');
const { handleError } = require('../utils/errorHandler');

const MAX_BODY_SIZE = 1024 * 1024; // 1 MB

/**
 * Validate form data
 */
function validateFormData(data) {
  if (!data.name || !data.email) {
    return false;
  }
  
  if (typeof data.name !== 'string' || typeof data.email !== 'string') {
    return false;
  }
  
  if (data.name.trim() === '' || data.email.trim() === '') {
    return false;
  }
  
  // Basic email validation
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!emailRegex.test(data.email)) {
    return false;
  }
  
  return true;
}

/**
 * Handle POST requests for form submission
 */
function handlePostRequest(req, res, pathname) {
  if (pathname !== '/submit') {
    return false; // Route not found
  }
  
  let body = '';
  let bodySize = 0;
  
  req.on('data', (chunk) => {
    bodySize += chunk.length;
    
    // Check if body size exceeds limit
    if (bodySize > MAX_BODY_SIZE) {
      handleError(res, 413, 'Payload Too Large', 'Request body exceeds maximum size of 1 MB');
      req.connection.destroy();
      return;
    }
    
    body += chunk.toString();
  });
  
  req.on('end', () => {
    try {
      // Parse form data
      const formData = querystring.parse(body);
      
      // Validate form data
      if (!validateFormData(formData)) {
        handleError(res, 400, 'Bad Request', 'Invalid form data. Please provide valid name and email.');
        return;
      }
      
      // Generate success page
      const html = generateSubmissionPage(formData.name, formData.email);
      sendHTMLResponse(res, 200, html);
      
    } catch (error) {
      console.error('Error parsing form data:', error);
      handleError(res, 400, 'Bad Request', 'Unable to process form data');
    }
  });
  
  req.on('error', (error) => {
    console.error('Request error:', error);
    handleError(res, 500, 'Internal Server Error', 'An error occurred while processing your request');
  });
  
  return true; // Route handled
}

module.exports = handlePostRequest;
