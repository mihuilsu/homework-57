# Node.js HTTP Server

![Node.js](https://img.shields.io/badge/node-%3E%3D14.0.0-brightgreen?logo=node.js)
![License](https://img.shields.io/badge/license-MIT-blue)
![HTTP](https://img.shields.io/badge/HTTP-Server-orange)
![Status](https://img.shields.io/badge/status-active-success)

A basic HTTP server built using only Node.js built-in modules (`http`, `url`, `querystring`). This project demonstrates fundamental web server concepts including routing, request handling, form processing, and security best practices without relying on any external frameworks.

## ✨ Features

- 🚀 **Pure Node.js** - No external dependencies, only built-in modules
- 🛣️ **Custom Routing** - Manual routing implementation for GET and POST requests
- 🔒 **Security Features** - XSS prevention, request size limiting, input validation
- 📝 **Form Processing** - Parse and validate form data from POST requests
- 🎨 **Dynamic HTML Generation** - Server-side HTML rendering
- ⚠️ **Error Handling** - Comprehensive error handling for all edge cases
- 📊 **HTTP Best Practices** - Proper headers, status codes, and MIME types

## 📋 Table of Contents

- [Installation](#installation)
- [Usage](#usage)
- [API Routes](#api-routes)
- [Project Structure](#project-structure)
- [Security Features](#security-features)
- [Implementation Constraints](#implementation-constraints)
- [Testing](#testing)
- [License](#license)

## 🚀 Installation

### Prerequisites

- Node.js >= 14.0.0

### Steps

1. Clone the repository:
```bash
git clone <repository-url>
cd nodejs-http-server
```

2. No additional dependencies to install! The server uses only Node.js built-in modules.

## 💻 Usage

### Start the Server

```bash
node server.js
```

Or use npm script:
```bash
npm start
```

The server will start on port 3000 by default. You'll see:
```
Server is running on http://localhost:3000
```

### Custom Port

Set a custom port using the `PORT` environment variable:
```bash
PORT=8080 node server.js
```

## 🛣️ API Routes

### GET Routes

#### `GET /`
**Home Page**

Returns the main landing page with navigation links.

**Example Request:**
```bash
curl http://localhost:3000/
```

**Response:**
```html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Home</title>
</head>
<body>
<h1>Home</h1>
<p>Welcome to the Home Page</p>
</body>
</html>
```

---

#### `GET /about`
**About Page**

Returns information about the application.

**Example Request:**
```bash
curl http://localhost:3000/about
```

**Response:**
```html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>About</title>
</head>
<body>
<h1>About</h1>
<p>Learn more about us</p>
</body>
</html>
```

---

#### `GET /contact`
**Contact Page**

Returns a contact form for user submissions.

**Example Request:**
```bash
curl http://localhost:3000/contact
```

**Response:**
HTML page with a form containing fields for name and email.

---

### POST Routes

#### `POST /submit`
**Form Submission**

Processes form data submitted from the contact page.

**Content-Type:** `application/x-www-form-urlencoded`

**Request Body Parameters:**
- `name` (required, string) - User's name (must not be empty)
- `email` (required, string) - User's email (must be valid email format)

**Example Request:**
```bash
curl -X POST http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=John Doe&email=john@example.com"
```

**Success Response (200):**
```html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Form Submitted</title>
</head>
<body>
<h1>Form Submitted</h1>
<p>Name: John Doe</p>
<p>Email: john@example.com</p>
</body>
</html>
```

**Error Response (400 - Bad Request):**
When form data is invalid or missing:
```html
<!DOCTYPE html>
<html>
<body>
<h1>400 Error</h1>
<p>Invalid form data. Please provide valid name and email.</p>
</body>
</html>
```

**Error Response (413 - Payload Too Large):**
When request body exceeds 1 MB:
```html
<!DOCTYPE html>
<html>
<body>
<h1>413 Error</h1>
<p>Request body exceeds maximum size of 1 MB</p>
</body>
</html>
```

---

### Error Routes

#### `404 - Not Found`
Any undefined route returns a 404 error page.

**Example Request:**
```bash
curl http://localhost:3000/nonexistent
```

**Response:**
```html
<!DOCTYPE html>
<html>
<body>
<h1>Page Not Found</h1>
<p>The page you are looking for does not exist.</p>
</body>
</html>
```

---

## 📁 Project Structure

```
nodejs-http-server/
├── server.js                 # Main server entry point
├── package.json              # Project metadata and scripts
├── .gitignore               # Git ignore rules
├── README.md                # Project documentation
├── routes/
│   └── router.js            # Main routing logic
├── handlers/
│   ├── getHandler.js        # GET request handler
│   └── postHandler.js       # POST request handler
└── utils/
    ├── htmlGenerator.js     # HTML page generation
    ├── errorHandler.js      # Error handling utilities
    └── responseHelper.js    # Response helper functions
```

### Module Descriptions

- **`server.js`** - Creates and starts the HTTP server, handles graceful shutdown
- **`routes/router.js`** - Routes incoming requests to appropriate handlers
- **`handlers/getHandler.js`** - Processes GET requests for static pages
- **`handlers/postHandler.js`** - Processes POST requests and form data
- **`utils/htmlGenerator.js`** - Generates HTML pages and sanitizes user input
- **`utils/errorHandler.js`** - Handles HTTP errors with appropriate responses
- **`utils/responseHelper.js`** - Helper functions for sending HTTP responses

## 🔒 Security Features

### XSS Prevention
All user input is sanitized before being displayed in HTML pages. The following characters are escaped:
- `<` → `&lt;`
- `>` → `&gt;`
- `&` → `&amp;`
- `"` → `&quot;`
- `'` → `&#x27;`
- `/` → `&#x2F;`

### Request Size Limiting
POST requests are limited to 1 MB to prevent denial-of-service attacks. Requests exceeding this limit receive a `413 Payload Too Large` response.

### Input Validation
Form submissions are validated to ensure:
- Both `name` and `email` fields are present
- Fields are not empty strings
- Email follows a valid format (basic regex validation)

### Security Headers
All responses include the following security headers:
- `Content-Type: text/html; charset=utf-8` - Prevents MIME type confusion
- `Content-Length` - Specifies exact response size
- `X-Content-Type-Options: nosniff` - Prevents MIME sniffing attacks

## ⚙️ Implementation Constraints

| Feature | Constraint |
|---------|-----------|
| **HTTP Methods** | Only GET and POST are supported |
| **Max POST Size** | 1 MB (1,048,576 bytes) |
| **Dependencies** | None - only Node.js built-in modules |
| **Minimum Node.js Version** | 14.0.0 |
| **Supported Routes** | `/`, `/about`, `/contact`, `/submit` |
| **Form Content Type** | `application/x-www-form-urlencoded` only |
| **Character Encoding** | UTF-8 |

## 🧪 Testing

### Manual Testing with cURL

**Test GET route:**
```bash
curl http://localhost:3000/
```

**Test POST route with valid data:**
```bash
curl -X POST http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=Alice&email=alice@example.com"
```

**Test POST route with invalid data:**
```bash
curl -X POST http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=&email="
```

**Test 404 error:**
```bash
curl http://localhost:3000/notfound
```

**Test payload size limit:**
```bash
# Generate a 2MB payload (exceeds 1MB limit)
dd if=/dev/zero bs=1024 count=2048 | curl -X POST \
  http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  --data-binary @-
```

### Testing with Postman

1. Import the following requests into Postman:
   - **GET** `http://localhost:3000/`
   - **GET** `http://localhost:3000/about`
   - **GET** `http://localhost:3000/contact`
   - **POST** `http://localhost:3000/submit`
     - Body type: `x-www-form-urlencoded`
     - Parameters: `name=Test` and `email=test@example.com`

2. Test various scenarios:
   - Valid submissions
   - Empty fields
   - Invalid email format
   - Non-existent routes

## 📝 HTTP Status Codes

The server uses the following HTTP status codes:

| Code | Description | Usage |
|------|-------------|-------|
| **200** | OK | Successful GET or POST request |
| **400** | Bad Request | Invalid form data |
| **404** | Not Found | Route does not exist |
| **405** | Method Not Allowed | HTTP method not supported |
| **413** | Payload Too Large | Request body exceeds 1 MB |
| **500** | Internal Server Error | Unexpected server error |

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👨‍💻 Author

Created as a learning project to demonstrate Node.js HTTP server fundamentals.

---

**Note:** This is an educational project demonstrating core Node.js concepts. For production applications, consider using established frameworks like Express.js which provide additional features, security, and community support.
