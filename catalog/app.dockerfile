# Build stage
FROM golang:1.24-alpine AS build

RUN apk --no-cache add gcc g++ make ca-certificates

WORKDIR /go/src/github.com/abhiii71/go-Micro

COPY go.mod go.sum ./
RUN go mod download

COPY catalog catalog

RUN go build -o /go/bin/app ./catalog/cmd/catalog

# Runtime stage
FROM alpine:3.11

WORKDIR /usr/bin

COPY --from=build /go/bin/app .

CMD ["./app"]
