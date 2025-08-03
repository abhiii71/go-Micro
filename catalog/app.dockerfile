# Stage 1: Build
FROM golang:1.21-alpine AS builder

# Install necessary build tools
RUN apk --no-cache add gcc g++ make ca-certificates

# Set working directory
WORKDIR /app

# Copy Go module files
COPY go.mod go.sum ./

# Copy vendor dependencies
COPY vendor ./vendor

# Copy catalog service code
COPY catalog ./catalog

# Build the binary
RUN go build -mod=vendor -o /app/bin/catalog ./catalog/cmd/catalog

# Stage 2: Run
FROM alpine:3.18

# Install CA certificates (for HTTPS support)
RUN apk --no-cache add ca-certificates

# Set working directory
WORKDIR /usr/bin

# Copy the compiled binary from the builder
COPY --from=builder /app/bin/catalog .

# Expose the port
EXPOSE 8080

# Run the service
CMD ["./catalog"]
