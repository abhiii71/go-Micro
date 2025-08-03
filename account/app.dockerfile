# Stage 1: Build the Go binary
FROM golang:1.24-alpine AS builder

# Use a faster mirror to avoid slow/hanging apk installs
RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.aliyun.com/' /etc/apk/repositories && \
    apk --no-cache add gcc g++ make ca-certificates


# Set working directory inside container
WORKDIR /app

# Copy module files
COPY go.mod go.sum ./

# Copy vendor directory
COPY vendor ./vendor

# Copy account service source code
COPY account ./account

# Build the binary using vendored modules
RUN go build -mod=vendor -o /app/bin/account ./account/cmd/account

# Stage 2: Run
FROM alpine:3.18

# Install CA certificates (for TLS/HTTPS support)
RUN apk --no-cache add ca-certificates

# Set working directory
WORKDIR /usr/bin

# Copy built binary from builder stage
COPY --from=builder /app/bin/account .

# Expose application port
EXPOSE 8080

# Run the binary
CMD ["./account"]
