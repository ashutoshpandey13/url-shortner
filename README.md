# URL Shortener Service

A simple URL shortening service built with Go that demonstrates dependency vulnerabilities and their fixes.

## ⚠️ Security Vulnerabilities

This project intentionally uses **vulnerable versions** of dependencies for educational purposes. Below are the vulnerabilities present and how to fix them.

### 1. Gin Web Framework (v1.7.0)

**Current Version:** `v1.7.0`  
**Vulnerability:** CVE-2020-28483 - Path Traversal vulnerability  
**Severity:** HIGH  
**Description:** Gin versions before v1.7.7 are vulnerable to path traversal attacks that could allow attackers to access files outside the intended directory.

**Fix:**
```bash
go get github.com/gin-gonic/gin@v1.9.1
```

**Recommended Version:** `v1.9.1` or later

---

### 2. Go-Redis (v7.4.0)

**Current Version:** `v7.4.0`  
**Vulnerability:** CVE-2021-41090 - Potential command injection  
**Severity:** MEDIUM  
**Description:** Older versions of go-redis may be vulnerable to command injection through improperly sanitized inputs.

**Fix:**
```bash
go get github.com/redis/go-redis/v9@v9.0.5
```

**Note:** This requires updating import paths from `github.com/go-redis/redis/v7` to `github.com/redis/go-redis/v9`

**Recommended Version:** `v9.0.5` or later

---

### 3. YAML v2 (v2.2.8)

**Current Version:** `v2.2.8`  
**Vulnerability:** CVE-2022-28948 - Denial of Service (DoS)  
**Severity:** HIGH  
**Description:** YAML v2 versions before v2.4.0 are vulnerable to a stack overflow that can lead to denial of service when parsing maliciously crafted YAML files.

**Fix:**
```bash
go get gopkg.in/yaml.v3@v3.0.1
```

**Note:** This requires updating import paths from `gopkg.in/yaml.v2` to `gopkg.in/yaml.v3`

**Recommended Version:** `v3.0.1` or later

---

### 4. Golang Crypto Package (v0.0.0-20200622213623-75b288015ac9)

**Current Version:** `v0.0.0-20200622213623-75b288015ac9` (June 2020)  
**Vulnerability:** Multiple CVEs including weak cryptographic implementations  
**Severity:** MEDIUM  
**Description:** Older versions of golang.org/x/crypto contain various cryptographic weaknesses.

**Fix:**
```bash
go get golang.org/x/crypto@latest
```

**Recommended Version:** Latest version

---

## Quick Fix All Vulnerabilities

To fix all vulnerabilities at once, run:

```bash
# Update all dependencies to secure versions
go get github.com/gin-gonic/gin@v1.9.1
go get github.com/redis/go-redis/v9@v9.0.5
go get gopkg.in/yaml.v3@v3.0.1
go get golang.org/x/crypto@latest

# Update imports in main.go
# Change: github.com/go-redis/redis/v7 -> github.com/redis/go-redis/v9
# Change: gopkg.in/yaml.v2 -> gopkg.in/yaml.v3

# Tidy up dependencies
go mod tidy
```

---

## Features

- **URL Shortening**: Convert long URLs into short, shareable links
- **Click Tracking**: Track the number of clicks for each shortened URL
- **Statistics API**: Get detailed statistics for shortened URLs
- **Redis Support**: Optional Redis backend for persistent storage
- **In-Memory Fallback**: Works without Redis using in-memory storage
- **Health Check**: Monitor service health and Redis connection status

---

## API Endpoints

### 1. Shorten URL
```bash
POST /api/shorten
Content-Type: application/json

{
  "url": "https://example.com/very/long/url"
}

Response:
{
  "short_code": "abc123",
  "short_url": "http://localhost:8080/abc123",
  "original_url": "https://example.com/very/long/url"
}
```

### 2. Redirect to Original URL
```bash
GET /:code

Example: GET /abc123
Redirects to the original URL
```

### 3. Get URL Statistics
```bash
GET /api/stats/:code

Example: GET /api/stats/abc123

Response:
{
  "short_code": "abc123",
  "original_url": "https://example.com/very/long/url",
  "created_at": "2026-05-15T08:30:00Z",
  "clicks": 42
}
```

### 4. Health Check
```bash
GET /api/health

Response:
{
  "status": "healthy",
  "redis": "connected",
  "time": "2026-05-15T08:30:00Z"
}
```

---

## Installation & Setup

### Prerequisites
- Go 1.20 or later
- Redis (optional, but recommended)

### Steps

1. **Clone the repository**
```bash
git clone <repository-url>
cd url-shortener
```

2. **Install dependencies** (vulnerable versions)
```bash
go mod download
```

3. **Start Redis** (optional)
```bash
docker run -d -p 6379:6379 redis:alpine
# OR
redis-server
```

4. **Run the application**
```bash
go run main.go
```

The service will start on `http://localhost:8080`

---

## Testing the Application

### Using curl

**Shorten a URL:**
```bash
curl -X POST http://localhost:8080/api/shorten \
  -H "Content-Type: application/json" \
  -d '{"url": "https://github.com"}'
```

**Access shortened URL:**
```bash
curl -L http://localhost:8080/abc123
```

**Get statistics:**
```bash
curl http://localhost:8080/api/stats/abc123
```

**Health check:**
```bash
curl http://localhost:8080/api/health
```

---

## Scanning for Vulnerabilities

### Using govulncheck

Install and run govulncheck to detect vulnerabilities:

```bash
# Install govulncheck
go install golang.org/x/vuln/cmd/govulncheck@latest

# Scan for vulnerabilities
govulncheck ./...
```

### Using nancy (Sonatype)

```bash
# Install nancy
go install github.com/sonatype-nexus-community/nancy@latest

# Scan dependencies
go list -json -m all | nancy sleuth
```

### Using Snyk

```bash
# Install Snyk CLI
npm install -g snyk

# Authenticate
snyk auth

# Test for vulnerabilities
snyk test
```

---

## Building for Production

**Build binary:**
```bash
go build -o url-shortener main.go
```

**Run binary:**
```bash
./url-shortener
```

**Build with Docker:**
```bash
docker build -t url-shortener .
docker run -p 8080:8080 url-shortener
```

---

## Project Structure

```
url-shortener/
├── main.go           # Main application code
├── go.mod            # Go module dependencies
├── go.sum            # Dependency checksums
├── README.md         # This file
├── Makefile          # Build and run commands
└── Dockerfile        # Docker configuration
```

---

## Security Best Practices

1. **Always keep dependencies updated** - Use `go get -u` regularly
2. **Scan for vulnerabilities** - Use tools like govulncheck, nancy, or Snyk
3. **Review security advisories** - Check GitHub Security Advisories
4. **Use dependency management** - Pin versions in go.mod
5. **Automate security checks** - Integrate scanning in CI/CD pipelines

---

## Educational Purpose

This project is designed to demonstrate:
- How vulnerable dependencies can exist in a project
- How to identify vulnerabilities using scanning tools
- How to update dependencies to fix security issues
- The importance of keeping dependencies up-to-date

**⚠️ WARNING:** Do not use this vulnerable version in production!

---

## License

MIT License - See LICENSE file for details

---

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

## Support

For issues or questions, please open an issue on GitHub.