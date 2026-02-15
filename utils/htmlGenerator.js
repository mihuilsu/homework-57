/**
 * Sanitize user input to prevent XSS attacks
 * Replaces dangerous characters with HTML entities
 */
function sanitizeInput(input) {
  if (typeof input !== 'string') {
    return '';
  }
  
  return input
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#x27;')
    .replace(/\//g, '&#x2F;');
}

/**
 * Generate a basic HTML page
 */
function generateHTML(title, body) {
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>${sanitizeInput(title)}</title>
<style>
  body {
    font-family: Arial, sans-serif;
    max-width: 800px;
    margin: 50px auto;
    padding: 20px;
    line-height: 1.6;
  }
  h1 {
    color: #333;
  }
  p {
    color: #666;
  }
  .error {
    color: #d32f2f;
  }
  .success {
    color: #388e3c;
  }
</style>
</head>
<body>
${body}
</body>
</html>`;
}

/**
 * Generate home page HTML
 */
function generateHomePage() {
  return generateHTML('Home', `
  <h1>Home</h1>
  <p>Welcome to the Home Page</p>
  <nav>
    <ul>
      <li><a href="/">Home</a></li>
      <li><a href="/about">About</a></li>
      <li><a href="/contact">Contact</a></li>
    </ul>
  </nav>
`);
}

/**
 * Generate about page HTML
 */
function generateAboutPage() {
  return generateHTML('About', `
  <h1>About</h1>
  <p>Learn more about us</p>
  <nav>
    <ul>
      <li><a href="/">Home</a></li>
      <li><a href="/about">About</a></li>
      <li><a href="/contact">Contact</a></li>
    </ul>
  </nav>
`);
}

/**
 * Generate contact page HTML
 */
function generateContactPage() {
  return generateHTML('Contact', `
  <h1>Contact</h1>
  <p>Get in touch</p>
  <form method="POST" action="/submit">
    <div style="margin-bottom: 10px;">
      <label for="name">Name:</label><br>
      <input type="text" id="name" name="name" required style="width: 100%; padding: 8px; margin-top: 5px;">
    </div>
    <div style="margin-bottom: 10px;">
      <label for="email">Email:</label><br>
      <input type="email" id="email" name="email" required style="width: 100%; padding: 8px; margin-top: 5px;">
    </div>
    <button type="submit" style="padding: 10px 20px; background-color: #4CAF50; color: white; border: none; cursor: pointer;">Submit</button>
  </form>
  <nav style="margin-top: 20px;">
    <ul>
      <li><a href="/">Home</a></li>
      <li><a href="/about">About</a></li>
      <li><a href="/contact">Contact</a></li>
    </ul>
  </nav>
`);
}

/**
 * Generate 404 error page
 */
function generate404Page() {
  return generateHTML('404 - Not Found', `
  <h1 class="error">Page Not Found</h1>
  <p>The page you are looking for does not exist.</p>
  <p><a href="/">Return to Home</a></p>
`);
}

/**
 * Generate submission success page
 */
function generateSubmissionPage(name, email) {
  return generateHTML('Form Submitted', `
  <h1 class="success">Form Submitted</h1>
  <p><strong>Name:</strong> ${sanitizeInput(name)}</p>
  <p><strong>Email:</strong> ${sanitizeInput(email)}</p>
  <p><a href="/contact">Submit another form</a></p>
  <p><a href="/">Return to Home</a></p>
`);
}

/**
 * Generate error page
 */
function generateErrorPage(statusCode, message) {
  return generateHTML(`${statusCode} - Error`, `
  <h1 class="error">${statusCode} Error</h1>
  <p>${sanitizeInput(message)}</p>
  <p><a href="/">Return to Home</a></p>
`);
}

module.exports = {
  sanitizeInput,
  generateHTML,
  generateHomePage,
  generateAboutPage,
  generateContactPage,
  generate404Page,
  generateSubmissionPage,
  generateErrorPage
};
