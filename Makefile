.PHONY: help build run test clean scan-vulnerabilities fix-vulnerabilities docker-build docker-run

# Default target
help:
	@echo "URL Shortener - Makefile Commands"
	@echo "=================================="
	@echo "make build              - Build the application"
	@echo "make run                - Run the application"
	@echo "make test               - Run tests"
	@echo "make clean              - Clean build artifacts"
	@echo "make scan-vulnerabilities - Scan for security vulnerabilities"
	@echo "make fix-vulnerabilities  - Update dependencies to fix vulnerabilities"
	@echo "make docker-build       - Build Docker image"
	@echo "make docker-run         - Run Docker container"
	@echo "make redis-start        - Start Redis using Docker"
	@echo "make redis-stop         - Stop Redis container"

# Build the application
build:
	@echo "Building URL Shortener..."
	go build -o bin/url-shortener main.go
	@echo "Build complete! Binary: bin/url-shortener"

# Run the application
run:
	@echo "Starting URL Shortener..."
	go run main.go

# Run tests
test:
	@echo "Running tests..."
	go test -v ./...

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	rm -rf bin/
	go clean
	@echo "Clean complete!"

# Scan for vulnerabilities using govulncheck
scan-vulnerabilities:
	@echo "Scanning for vulnerabilities..."
	@echo "Installing govulncheck if not present..."
	@go install golang.org/x/vuln/cmd/govulncheck@latest
	@echo ""
	@echo "Running vulnerability scan..."
	govulncheck ./...
	@echo ""
	@echo "Scan complete! Check output above for vulnerabilities."

# Fix vulnerabilities by updating dependencies
fix-vulnerabilities:
	@echo "Fixing vulnerabilities by updating dependencies..."
	@echo ""
	@echo "⚠️  WARNING: This will update dependencies and may require code changes!"
	@echo ""
	@read -p "Continue? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		echo "Updating Gin framework..."; \
		go get github.com/gin-gonic/gin@v1.9.1; \
		echo "Updating Redis client..."; \
		go get github.com/redis/go-redis/v9@v9.0.5; \
		echo "Updating YAML parser..."; \
		go get gopkg.in/yaml.v3@v3.0.1; \
		echo "Updating crypto package..."; \
		go get golang.org/x/crypto@latest; \
		echo "Tidying dependencies..."; \
		go mod tidy; \
		echo ""; \
		echo "✅ Dependencies updated!"; \
		echo "⚠️  NOTE: You need to update import statements in main.go:"; \
		echo "  - github.com/go-redis/redis/v7 -> github.com/redis/go-redis/v9"; \
		echo "  - gopkg.in/yaml.v2 -> gopkg.in/yaml.v3"; \
	else \
		echo "Update cancelled."; \
	fi

# Build Docker image
docker-build:
	@echo "Building Docker image..."
	docker build -t url-shortener:latest .
	@echo "Docker image built successfully!"

# Run Docker container
docker-run:
	@echo "Running Docker container..."
	docker run -d -p 8080:8080 --name url-shortener url-shortener:latest
	@echo "Container started! Access at http://localhost:8080"

# Start Redis using Docker
redis-start:
	@echo "Starting Redis container..."
	docker run -d -p 6379:6379 --name redis-url-shortener redis:alpine
	@echo "Redis started on port 6379"

# Stop Redis container
redis-stop:
	@echo "Stopping Redis container..."
	docker stop redis-url-shortener
	docker rm redis-url-shortener
	@echo "Redis stopped"

# Install dependencies
deps:
	@echo "Installing dependencies..."
	go mod download
	@echo "Dependencies installed!"

# Format code
fmt:
	@echo "Formatting code..."
	go fmt ./...
	@echo "Code formatted!"

# Run linter
lint:
	@echo "Running linter..."
	@go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
	golangci-lint run
	@echo "Linting complete!"

# Show dependency tree
deps-tree:
	@echo "Dependency tree:"
	go mod graph

# Update all dependencies (careful!)
deps-update:
	@echo "Updating all dependencies..."
	go get -u ./...
	go mod tidy
	@echo "Dependencies updated!"

# Show current vulnerabilities in a readable format
show-vulns:
	@echo "Current Vulnerable Dependencies:"
	@echo "================================"
	@echo ""
	@echo "1. Gin Web Framework"
	@echo "   Current: v1.7.0"
	@echo "   CVE: CVE-2020-28483 (Path Traversal)"
	@echo "   Fix: go get github.com/gin-gonic/gin@v1.9.1"
	@echo ""
	@echo "2. Go-Redis"
	@echo "   Current: v7.4.0"
	@echo "   CVE: CVE-2021-41090 (Command Injection)"
	@echo "   Fix: go get github.com/redis/go-redis/v9@v9.0.5"
	@echo ""
	@echo "3. YAML v2"
	@echo "   Current: v2.2.8"
	@echo "   CVE: CVE-2022-28948 (DoS)"
	@echo "   Fix: go get gopkg.in/yaml.v3@v3.0.1"
	@echo ""
	@echo "4. Golang Crypto"
	@echo "   Current: v0.0.0-20200622213623-75b288015ac9"
	@echo "   Multiple CVEs"
	@echo "   Fix: go get golang.org/x/crypto@latest"
	@echo ""
	@echo "Run 'make fix-vulnerabilities' to fix all issues"