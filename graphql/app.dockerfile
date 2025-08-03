# Build stage
FROM golang:1.24-alpine AS build

RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.aliyun.com/' /etc/apk/repositories && \
    apk --no-cache add gcc g++ make ca-certificates

WORKDIR /go/src/github.com/abhiii71/go-Micro

COPY go.mod go.sum ./
RUN go mod download

COPY account account
COPY catalog catalog
COPY order order
COPY graphql graphql

RUN go build -o /go/bin/app ./graphql

# Runtime stage
FROM alpine:3.11

WORKDIR /usr/bin

COPY --from=build /go/bin/app .

EXPOSE 8080

CMD ["./app"]
