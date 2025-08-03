# Stage 1: Build the Go binary
FROM golang:1.24-alpine AS builder

# Use a faster mirror to avoid slow/hanging apk installs
RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.aliyun.com/' /etc/apk/repositories && \
    apk --no-cache add gcc g++ make ca-certificates

# Set the working directory
WORKDIR /go/src/github.com/abhiii71/go-Micro

# Copy Go module files
COPY go.mod go.sum ./

# Copy vendored dependencies
COPY vendor vendor

# Copy service directories
COPY account account
COPY catalog catalog
COPY order order
COPY graphql graphql

# Build the GraphQL service
RUN GO111MODULE=on go build -mod vendor -o /go/bin/app ./graphql

# Stage 2: Create a minimal runtime image
FROM alpine:3.11

# Set working directory
WORKDIR /usr/bin

# Copy the built binary from the build stage
COPY --from=builder /go/bin/app .

# Expose the port the app runs on
EXPOSE 8080

# Run the app
CMD ["./app"]