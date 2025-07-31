FROM golang:1.13-alpine3.11 AS build 

RUN apk --no-cache add gcc c++ make  ca-certificates

WORKDIR /home/abhiii71/go-projects/personal/go-grpc-graphql-micro/catalog

COPY go.mod go.sum ./

copy vendor vendor

copy catalog catalog

RUN GO111MODULE=on go build -mod vendor  -o /go/bin/app ./catalog/cmd/catalog


FROM alpine:3.11

WORKDIR /usr/bin

COPY --from=build /go/bin .

EXPOSE 8080

CMD ["app"]