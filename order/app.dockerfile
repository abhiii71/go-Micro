

# Stage 1: Build
FROM golang:1.21-alpine AS builder

# Install build tools
RUN apk --no-cache add gcc g++ make ca-certificates

# Set working directory
WORKDIR /app

# Copy go.mod and go.sum
COPY go.mod go.sum ./

# Copy vendor folder
COPY vendor ./vendor

# Copy the order service source code
COPY order ./order

# Build the Go binary with vendoring
RUN go build -mod=vendor -o /app/bin/order ./order/cmd/order

# Stage 2: Run
FROM alpine:3.18

# Add CA certificates (important for HTTPS requests from inside container)
RUN apk --no-cache add ca-certificates

# Set working directory
WORKDIR /usr/bin

# Copy binary from build stage
COPY --from=builder /app/bin/order .

# Expose service port
EXPOSE 8080

# Run the binary
CMD ["./order"]
