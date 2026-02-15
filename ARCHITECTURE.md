# Architecture Documentation

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                          Client                              │
│                  (Browser / cURL / Postman)                  │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ HTTP Request
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                       server.js                              │
│                   (HTTP Server Entry Point)                  │
│                                                              │
│  • Creates HTTP Server                                       │
│  • Listens on PORT (default: 3000)                          │
│  • Handles graceful shutdown                                │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ Request → Response
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                    routes/router.js                          │
│                   (Request Router)                           │
│                                                              │
│  • Parses URL and method                                     │
│  • Routes to appropriate handler                             │
│  • Returns 404 for unknown routes                           │
│  • Returns 405 for unsupported methods                      │
└─────────┬──────────────────────────────┬────────────────────┘
          │                              │
    GET Request                    POST Request
          │                              │
          ▼                              ▼
┌──────────────────────┐      ┌──────────────────────┐
│ handlers/            │      │ handlers/            │
│ getHandler.js        │      │ postHandler.js       │
│                      │      │                      │
│ • Routes:            │      │ • Route: /submit     │
│   - /                │      │ • Validates data     │
│   - /about           │      │ • Limits body size   │
│   - /contact         │      │ • Parses form data   │
└──────────┬───────────┘      └───────────┬──────────┘
           │                              │
           │                              │
           └──────────┬───────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│                     utils/                                   │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ htmlGenerator.js                                    │    │
│  │ • Generates HTML pages                              │    │
│  │ • Sanitizes user input (XSS prevention)            │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ errorHandler.js                                     │    │
│  │ • Handles HTTP errors                               │    │
│  │ • Generates error pages                             │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ responseHelper.js                                   │    │
│  │ • Sends HTML responses                              │    │
│  │ • Sets proper headers                               │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                      │
                      │ HTML Response
                      ▼
┌─────────────────────────────────────────────────────────────┐
│                          Client                              │
│                     (Receives Response)                      │
└─────────────────────────────────────────────────────────────┘
```

## Request Flow

### GET Request Flow

```
1. Client sends GET request
   │
   ├─→ server.js receives request
   │
   ├─→ router.js parses URL and method
   │
   ├─→ getHandler.js processes route
   │   │
   │   ├─→ Matches route (/, /about, /contact)
   │   │
   │   ├─→ htmlGenerator.js creates page
   │   │
   │   └─→ responseHelper.js sends response
   │
   └─→ Client receives HTML page
```

### POST Request Flow

```
1. Client sends POST request with form data
   │
   ├─→ server.js receives request
   │
   ├─→ router.js parses URL and method
   │
   ├─→ postHandler.js processes route
   │   │
   │   ├─→ Checks route is /submit
   │   │
   │   ├─→ Receives body chunks
   │   │
   │   ├─→ Validates body size (max 1MB)
   │   │
   │   ├─→ Parses form data with querystring
   │   │
   │   ├─→ Validates required fields
   │   │   │
   │   │   ├─→ Valid: Generate success page
   │   │   │
   │   │   └─→ Invalid: Send 400 error
   │   │
   │   └─→ htmlGenerator.js creates response
   │
   └─→ Client receives response
```

### Error Handling Flow

```
Error occurs
   │
   ├─→ errorHandler.js catches error
   │
   ├─→ Determines error type:
   │   │
   │   ├─→ 404: Not Found
   │   ├─→ 400: Bad Request
   │   ├─→ 413: Payload Too Large
   │   ├─→ 405: Method Not Allowed
   │   └─→ 500: Internal Server Error
   │
   ├─→ htmlGenerator.js creates error page
   │
   └─→ responseHelper.js sends error response
```

## Module Responsibilities

### server.js
**Role:** Application Entry Point
- Creates HTTP server instance
- Configures port (environment variable or default)
- Delegates requests to router
- Handles process signals (SIGTERM)
- Global error catching

### routes/router.js
**Role:** Request Dispatcher
- Parses incoming requests
- Extracts pathname and method
- Routes to appropriate handler
- Returns 404 for unknown routes
- Returns 405 for unsupported methods

### handlers/getHandler.js
**Role:** GET Request Processor
- Handles static page routes
- Maps routes to HTML generators
- Returns 200 OK with HTML content

**Supported Routes:**
- `/` → Home page
- `/about` → About page
- `/contact` → Contact page with form

### handlers/postHandler.js
**Role:** POST Request Processor
- Handles form submissions
- Implements request body streaming
- Enforces size limits (1MB max)
- Parses URL-encoded form data
- Validates input data
- Returns success or error response

**Supported Routes:**
- `/submit` → Form submission

**Validation Rules:**
- Name must be present and non-empty
- Email must be present and valid format
- Body size must not exceed 1MB

### utils/htmlGenerator.js
**Role:** HTML Content Generator
- Generates all HTML pages
- Implements XSS prevention
- Provides consistent styling
- Creates error pages

**Security Features:**
- Sanitizes all user input
- Escapes HTML special characters
- Prevents script injection

### utils/errorHandler.js
**Role:** Error Response Manager
- Centralizes error handling
- Generates appropriate error pages
- Sets correct HTTP status codes
- Provides consistent error format

### utils/responseHelper.js
**Role:** Response Helper
- Sends HTML responses
- Sets proper HTTP headers
- Calculates content length
- Sets security headers

## Security Architecture

### Input Validation Layer
```
User Input
   │
   ├─→ Type checking
   ├─→ Presence validation
   ├─→ Format validation (email)
   ├─→ Size validation
   │
   └─→ Sanitization (XSS prevention)
```

### XSS Prevention
All user input is sanitized by replacing:
- `<` → `&lt;`
- `>` → `&gt;`
- `&` → `&amp;`
- `"` → `&quot;`
- `'` → `&#x27;`
- `/` → `&#x2F;`

### Request Size Limiting
```
POST Request
   │
   ├─→ Stream body chunks
   │
   ├─→ Track cumulative size
   │
   ├─→ Size > 1MB?
   │   │
   │   ├─→ Yes: Destroy connection
   │   │         Return 413 error
   │   │
   │   └─→ No: Continue processing
   │
   └─→ Parse and validate
```

## Header Security

All responses include:
- `Content-Type: text/html; charset=utf-8` - Prevents MIME confusion
- `Content-Length: [bytes]` - Exact size specification
- `X-Content-Type-Options: nosniff` - Prevents MIME sniffing

## Data Flow Diagram

```
                    ┌────────────┐
                    │   Client   │
                    └─────┬──────┘
                          │
                    HTTP Request
                          │
                    ┌─────▼──────┐
                    │   Server   │
                    └─────┬──────┘
                          │
                    ┌─────▼──────┐
                    │   Router   │
                    └──┬─────┬───┘
                       │     │
                  GET  │     │  POST
                       │     │
        ┌──────────────▼     ▼──────────────┐
        │                                    │
  ┌─────▼─────┐                    ┌────────▼────────┐
  │    GET    │                    │      POST       │
  │  Handler  │                    │    Handler      │
  └─────┬─────┘                    └────────┬────────┘
        │                                    │
        │         ┌──────────────┐          │
        └────────►│    Utils     │◄─────────┘
                  │              │
                  │ • HTML Gen   │
                  │ • Sanitize   │
                  │ • Error      │
                  └──────┬───────┘
                         │
                   HTML Response
                         │
                  ┌──────▼───────┐
                  │    Client    │
                  └──────────────┘
```

## Error Handling Strategy

### Error Types and Handling

| Error Type | Handler | Response |
|-----------|---------|----------|
| Route not found | router.js | 404 HTML page |
| Invalid method | router.js | 405 error |
| Empty form fields | postHandler.js | 400 error |
| Invalid email | postHandler.js | 400 error |
| Body too large | postHandler.js | 413 error |
| Unexpected error | server.js | 500 error |

### Error Response Structure
All errors return:
1. Appropriate HTTP status code
2. HTML error page with:
   - Error code and message
   - User-friendly explanation
   - Link back to home page

## Performance Considerations

### Streaming
- POST body data is streamed in chunks
- Prevents memory overflow on large requests
- Enables early termination for oversized requests

### Synchronous Operations
- HTML generation is synchronous (fast)
- No blocking I/O operations
- CPU-bound work is minimal

### Memory Management
- Request body limited to 1MB
- No persistent data storage
- Garbage collection handles cleanup

## Extension Points

### Adding New Routes
1. Add route handler in `handlers/`
2. Add HTML generator in `utils/htmlGenerator.js`
3. Register route in `routes/router.js`

### Adding New Features
- **File uploads:** Implement multipart form parsing
- **Session management:** Add cookie handling
- **Database:** Add database module in `utils/`
- **API endpoints:** Add JSON response helpers
- **Static files:** Add static file serving

### Middleware Pattern
Current architecture can be extended with middleware:
```javascript
// Example middleware structure
function middleware(req, res, next) {
  // Pre-processing
  next();
  // Post-processing
}
```

## Testing Strategy

### Unit Testing (Potential)
- Test individual functions in isolation
- Mock request/response objects
- Test sanitization functions
- Test validation logic

### Integration Testing
- Test complete request/response cycle
- Test all routes
- Test error conditions
- Test security features

### Load Testing
- Test concurrent requests
- Test large payloads
- Test error recovery

## Scalability Considerations

### Current Limitations
- Single-threaded (Node.js default)
- No caching
- No load balancing
- No horizontal scaling

### Future Improvements
- Use Node.js cluster module
- Add reverse proxy (Nginx)
- Implement caching
- Add load balancer
- Use process manager (PM2)

## Dependencies

### Built-in Node.js Modules Used
- `http` - HTTP server functionality
- `url` - URL parsing
- `querystring` - Form data parsing

### No External Dependencies
- Zero npm packages required
- Reduces attack surface
- Simplifies deployment
- No version conflicts
