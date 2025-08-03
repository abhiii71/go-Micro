
---

# Microservices: gRPC, GraphQL, Docker, Postgres, Elasticsearch

This project demonstrates building a scalable and production-ready microservices architecture using Go. It includes services for Account, Catalog, and Order handling, all wired through gRPC and exposed via a GraphQL Gateway. Data is stored in PostgreSQL, and Elasticsearch is used for product search.

---

##  Prerequisites

* Go (v1.20+)
* Docker & Docker Compose
* Protobuf Compiler (`protoc`)
* [gqlgen](https://github.com/99designs/gqlgen)
* Microservices concepts

---

##  What’s Included

* **3 Microservices**: `account`, `catalog`, `order`
* **GraphQL Gateway** to aggregate service responses
* **PostgreSQL** for persistent data storage
* **Elasticsearch** integration in catalog service
* **Docker Compose** to orchestrate everything

---

##  Project Structure

```
.
├── account
├── catalog
├── order
├── graphql
├── docker-compose.yml
├── go.mod
├── go.sum
```

### Microservice Structure (Example: `account`)

```
account/
├── account.proto
├── app.dockerfile
├── db.dockerfile
├── client.go
├── cmd/
│   └── account/
│       └── main.go
├── repository.go
├── server.go
├── service.go
├── pb/
│   ├── account.pb.go
│   └── account_grpc.pb.go
├── up.sql
```

---

##  Setup Instructions

### 1. Generate gRPC Code

```bash
# Inside each microservice (account, catalog, order)
protoc --go_out=./pb --go-grpc_out=./pb service.proto
```

### 2. GraphQL Setup

```bash
cd graphql
go get github.com/99designs/gqlgen@v0.17.78
go run github.com/99designs/gqlgen generate
```

If you face issues:

```bash
rm generated.go models_gen.go
go mod vendor
go run github.com/99designs/gqlgen generate
```

### 3. Running the Services Individually

Export environment variables for gRPC service URLs:

```bash
export ACCOUNT_SERVICE_URL=localhost:50051
export CATALOG_SERVICE_URL=localhost:50052
export ORDER_SERVICE_URL=localhost:50053
cd graphql
go run .
```

GraphQL Playground:

* [http://localhost:8080/playground](http://localhost:8080/playground)

---

##  Running with Docker Compose

```bash
docker-compose up --build
```

Ensure:

* All ports are open
* PostgreSQL is accessible
* All services are healthy

---

##  GraphQL Examples

### Create Account

```graphql
mutation {
  createAccount(account: {name: "New Account"}) {
    id
    name
  }
}
```

### Query Accounts

```graphql
query {
  accounts {
    id
    name
  }
}
```

### Create Product

```graphql
mutation {
  createProduct(product: {
    name: "New Product",
    description: "A new product",
    price: 19.99
  }) {
    id
    name
    price
  }
}
```

### Query Products

```graphql
query {
  products {
    id
    name
    price
  }
}
```

### Create Order

```graphql
mutation {
  createOrder(order: {
    accountId: "ACCOUNT_ID_HERE",
    products: [{id: "PRODUCT_ID_HERE", quantity: 1}]
  }) {
    id
    totalPrice
    products {
      name
      quantity
    }
  }
}
```

---

##  Common Issues

| Problem                              | Fix                                                             |
| ------------------------------------ | --------------------------------------------------------------- |
| `pq: password authentication failed` | Check DB credentials in `main.go` or Docker env                 |
| `pq: syntax error at or near ","`    | Double-check SQL queries or JSON decoding                       |
| GraphQL resolvers fail               | Delete and regenerate gqlgen files                              |
| Product `price: 0`                   | Confirm correct data types and serialization from Go to GraphQL |

---

##  Advanced Queries

### Paginated Search

```graphql
query {
  products(pagination: {skip: 0, take: 5}, query: "New Product") {
    id
    name
    description
    price
  }
}
```

### Get Orders with Products

```graphql
query {
  accounts(id: "ACCOUNT_ID_HERE") {
    name
    orders {
      id
      totalPrice
      products {
        name
        quantity
        price
      }
    }
  }
}
```

##  Contributors

* [Abhishek ](https://www.linkedin.com/in/abhiii71/)

---
