# Usage Examples

This file contains practical examples for testing the HTTP server.

## Starting the Server

```bash
# Default port (3000)
node server.js

# Custom port
PORT=8080 node server.js

# With npm
npm start
```

## GET Requests

### Home Page
```bash
curl http://localhost:3000/
```

### About Page
```bash
curl http://localhost:3000/about
```

### Contact Page
```bash
curl http://localhost:3000/contact
```

### Non-existent Route (404)
```bash
curl -i http://localhost:3000/notfound
```

## POST Requests

### Valid Form Submission
```bash
curl -X POST http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=John Doe&email=john@example.com"
```

### Invalid Form Submission (Empty Fields)
```bash
curl -X POST http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=&email="
```

### Invalid Email Format
```bash
curl -X POST http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=John&email=invalid-email"
```

### Special Characters in Input (XSS Prevention Test)
```bash
curl -X POST http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=<script>alert('xss')</script>&email=test@example.com"
```

Expected output should show escaped HTML:
```
Name: &lt;script&gt;alert(&#x27;xss&#x27;)&lt;&#x2F;script&gt;
```

## Testing with Headers

### View Response Headers
```bash
curl -i http://localhost:3000/
```

Expected headers:
```
HTTP/1.1 200 OK
Content-Type: text/html; charset=utf-8
Content-Length: [size]
X-Content-Type-Options: nosniff
```

## Method Not Allowed Test

```bash
curl -X PUT http://localhost:3000/
curl -X DELETE http://localhost:3000/
```

Both should return 405 Method Not Allowed.

## Large Payload Test (413 Error)

```bash
# Generate a 2MB payload (exceeds 1MB limit)
python3 -c "print('name=test&email=test@example.com&' + 'a' * 2097152)" | \
  curl -X POST http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  --data-binary @-
```

Or with dd:
```bash
dd if=/dev/zero bs=1024 count=2048 2>/dev/null | \
  curl -X POST http://localhost:3000/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  --data-binary @-
```

## Browser Testing

1. Open browser and navigate to:
   - `http://localhost:3000/`
   - `http://localhost:3000/about`
   - `http://localhost:3000/contact`

2. On the contact page, fill in the form and submit it.

3. Try submitting with empty fields to see validation in action.

## Postman Collection

Import these requests into Postman:

### Collection Structure
```
GET  http://localhost:3000/
GET  http://localhost:3000/about
GET  http://localhost:3000/contact
GET  http://localhost:3000/notfound
POST http://localhost:3000/submit
  Body (x-www-form-urlencoded):
    name: John Doe
    email: john@example.com
```

## Performance Testing with Apache Bench

```bash
# Install apache2-utils if needed
sudo apt-get install apache2-utils

# Test GET requests (100 requests, 10 concurrent)
ab -n 100 -c 10 http://localhost:3000/

# Test POST requests
ab -n 100 -c 10 -p post_data.txt -T application/x-www-form-urlencoded http://localhost:3000/submit
```

Create `post_data.txt`:
```
name=Test&email=test@example.com
```

## Automated Test Script

Create a file `test.sh`:

```bash
#!/bin/bash

BASE_URL="http://localhost:3000"

echo "Testing GET /"
curl -s -o /dev/null -w "%{http_code}\n" $BASE_URL/

echo "Testing GET /about"
curl -s -o /dev/null -w "%{http_code}\n" $BASE_URL/about

echo "Testing GET /contact"
curl -s -o /dev/null -w "%{http_code}\n" $BASE_URL/contact

echo "Testing 404"
curl -s -o /dev/null -w "%{http_code}\n" $BASE_URL/notfound

echo "Testing valid POST"
curl -s -o /dev/null -w "%{http_code}\n" -X POST $BASE_URL/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=Test&email=test@example.com"

echo "Testing invalid POST"
curl -s -o /dev/null -w "%{http_code}\n" -X POST $BASE_URL/submit \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "name=&email="

echo "All tests completed!"
```

Run it:
```bash
chmod +x test.sh
./test.sh
```

Expected output:
```
Testing GET /
200
Testing GET /about
200
Testing GET /contact
200
Testing 404
404
Testing valid POST
200
Testing invalid POST
400
All tests completed!
```
