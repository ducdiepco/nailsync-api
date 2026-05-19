# NailSync API

Rails 8.1 JSON API backend for the NailSync nail salon point-of-sale system. Manages tickets, customers, technicians, and the service catalog. Designed to be called by the NailSync Android app.

## Android App

The companion Android app lives at `~/AndroidStudioProjects/NailSync/`. Both apps share the same domain model. **Any feature that touches data must be applied to both** — see `CLAUDE.md` in the Android project for the full sync checklist and schema mapping.

## Requirements

| Dependency | Version |
|------------|---------|
| Ruby | 3.3+ |
| Rails | 8.1+ |
| PostgreSQL | 14+ |

## Setup

### 1. Install dependencies

```bash
bundle install
```

### 2. Start PostgreSQL

**Postgres.app (macOS):**
```bash
/Applications/Postgres.app/Contents/Versions/15/bin/pg_ctl \
  -D ~/Library/Application\ Support/Postgres/var-15 \
  -l /tmp/postgres.log start
```

**Homebrew:**
```bash
brew services start postgresql@15
```

### 3. Create and migrate the database

```bash
rails db:create db:migrate
```

### 4. Seed initial data

```bash
rails db:seed
```

This creates:
- **1 owner account** — `owner@nailsync.com` / `nailsync123` (change after first login)
- **8 technicians** — Amy, Lisa, Maria, Cindy, Jenny, Tracy, Ruby, Michelle
- **31 catalog services** across 4 categories (NAILS, WAXING, FACIAL, MASSAGE)

### 5. Start the server

```bash
rails server -p 3000
```

Health check: `GET http://localhost:3000/up` → HTTP 200

---

## Authentication

All endpoints (except `/auth/login`) require a JWT bearer token.

**Login to get a token:**
```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"owner@nailsync.com","password":"nailsync123"}'
```
```json
{ "token": "eyJhbGci..." }
```

**Use the token on every subsequent request:**
```
Authorization: Bearer eyJhbGci...
```

Tokens expire after **24 hours**.

---

## API Reference

Base URL: `http://localhost:3000/api/v1`

All requests and responses use `Content-Type: application/json`.

### Auth

#### `POST /auth/login`

| Field | Type | Required |
|-------|------|----------|
| email | string | yes |
| password | string | yes |

**Response `200`**
```json
{ "token": "eyJhbGci..." }
```

**Response `401`**
```json
{ "error": "Invalid email or password" }
```

---

### Tickets

A ticket represents a customer's visit. It holds one or more services, tracks status through the workflow, and computes pricing automatically.

**Ticket status workflow:**
```
WAITING → ASSIGNED → IN_PROGRESS → READY_FOR_PAYMENT → PAID
                                                      → CANCELLED (any active stage)
```

**Ticket object:**
```json
{
  "id": 1,
  "customer_name": "Jane Smith",
  "customer_id": 3,
  "status": "WAITING",
  "tip": 0.0,
  "subtotal": 85.0,
  "tax": 7.23,
  "total": 92.23,
  "created_at": "2026-05-18T21:00:00.000Z",
  "services": [ ... ]
}
```

#### `GET /tickets`

Returns all tickets, newest first.

```bash
curl http://localhost:3000/api/v1/tickets \
  -H "Authorization: Bearer $TOKEN"
```

**Response `200`** — array of ticket objects.

---

#### `POST /tickets`

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| customer_name | string | yes | Display name on the ticket |
| customer_id | integer | no | Links to a customer account |

```bash
curl -X POST http://localhost:3000/api/v1/tickets \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"customer_name":"Jane Smith","customer_id":3}'
```

**Response `201`** — created ticket object.

---

#### `GET /tickets/:id`

```bash
curl http://localhost:3000/api/v1/tickets/1 \
  -H "Authorization: Bearer $TOKEN"
```

**Response `200`** — ticket object with full `services` array.

---

#### `PATCH /tickets/:id/status`

| Field | Type | Required | Valid values |
|-------|------|----------|-------------|
| status | string | yes | `WAITING`, `ASSIGNED`, `IN_PROGRESS`, `READY_FOR_PAYMENT`, `PAID`, `CANCELLED` |

```bash
curl -X PATCH http://localhost:3000/api/v1/tickets/1/status \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"status":"ASSIGNED"}'
```

**Response `200`** — updated ticket object.

---

#### `POST /tickets/:id/checkout`

Sets the tip and marks the ticket as `PAID` in one step. Returns the final ticket with computed `total` (subtotal + 8.5% tax + tip).

| Field | Type | Required |
|-------|------|----------|
| tip | number | yes (pass `0` for no tip) |

```bash
curl -X POST http://localhost:3000/api/v1/tickets/1/checkout \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tip":10.00}'
```

**Response `200`** — ticket object with `status: "PAID"` and updated `total`.

---

#### `POST /tickets/:id/combine`

Moves all services from the source ticket into this ticket, then cancels the source. Both tickets must be in an active status (`WAITING`, `ASSIGNED`, `IN_PROGRESS`, or `READY_FOR_PAYMENT`). The operation is atomic.

| Field | Type | Required |
|-------|------|----------|
| source_ticket_id | integer | yes |

```bash
curl -X POST http://localhost:3000/api/v1/tickets/1/combine \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"source_ticket_id":2}'
```

**Response `200`** — updated ticket object (now contains merged services).

---

### Ticket Services

A ticket service is a line item on a ticket — a snapshot of a catalog service with an optional technician assignment.

**Ticket service object:**
```json
{
  "id": 5,
  "service_name": "Gel Manicure",
  "catalog_service_id": 3,
  "technician_id": 2,
  "technician_name": "Amy",
  "price": 40.0,
  "duration_minutes": 45
}
```

#### `POST /tickets/:ticket_id/services`

Adds a catalog service to the ticket. Price and duration are snapshotted from the catalog at the time of adding.

| Field | Type | Required |
|-------|------|----------|
| catalog_service_id | integer | yes |

```bash
curl -X POST http://localhost:3000/api/v1/tickets/1/services \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"catalog_service_id":3}'
```

**Response `201`** — ticket service object.

---

#### `DELETE /tickets/:ticket_id/services/:id`

Removes a service from the ticket.

```bash
curl -X DELETE http://localhost:3000/api/v1/tickets/1/services/5 \
  -H "Authorization: Bearer $TOKEN"
```

**Response `204 No Content`**

---

#### `PATCH /tickets/:ticket_id/services/:id/technician`

Assigns or unassigns a technician for a specific service. Pass `null` (or omit `technician_id`) to unassign.

| Field | Type | Required |
|-------|------|----------|
| technician_id | integer or null | yes |

```bash
# Assign
curl -X PATCH http://localhost:3000/api/v1/tickets/1/services/5/technician \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"technician_id":2}'

# Unassign
curl -X PATCH http://localhost:3000/api/v1/tickets/1/services/5/technician \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"technician_id":null}'
```

**Response `200`** — updated ticket service object.

---

### Customers

Customer accounts are created and managed by the owner. Tickets can optionally be linked to a customer via `customer_id`.

**Customer object:**
```json
{
  "id": 1,
  "first_name": "Jane",
  "last_name": "Doe",
  "full_name": "Jane Doe",
  "phone": "555-1234",
  "email": "jane@example.com",
  "date_of_birth": "1990-05-15",
  "created_at": "2026-05-18T21:00:00.000Z"
}
```

#### `GET /customers`

Returns all customers sorted by last name, then first name.

```bash
curl http://localhost:3000/api/v1/customers \
  -H "Authorization: Bearer $TOKEN"
```

**Response `200`** — array of customer objects.

---

#### `POST /customers`

| Field | Type | Required |
|-------|------|----------|
| first_name | string | yes |
| last_name | string | yes |
| phone | string | no |
| email | string | no |
| date_of_birth | string | no | ISO format `YYYY-MM-DD` |

```bash
curl -X POST http://localhost:3000/api/v1/customers \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"first_name":"Jane","last_name":"Doe","phone":"555-1234","email":"jane@example.com","date_of_birth":"1990-05-15"}'
```

**Response `201`** — created customer object.

---

#### `GET /customers/:id`

```bash
curl http://localhost:3000/api/v1/customers/1 \
  -H "Authorization: Bearer $TOKEN"
```

**Response `200`** — customer object.

---

#### `PATCH /customers/:id`

Updates any subset of customer fields.

```bash
curl -X PATCH http://localhost:3000/api/v1/customers/1 \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"phone":"555-9999"}'
```

**Response `200`** — updated customer object.

---

### Catalog Services

Read-only. The 31 services are seeded once and serve as the menu for adding services to tickets.

**Catalog service object:**
```json
{
  "id": 1,
  "name": "Gel Manicure",
  "price": 40.0,
  "duration_minutes": 45,
  "category": "NAILS"
}
```

Categories: `NAILS`, `WAXING`, `FACIAL`, `MASSAGE`

#### `GET /catalog_services`

```bash
curl http://localhost:3000/api/v1/catalog_services \
  -H "Authorization: Bearer $TOKEN"
```

**Response `200`** — array of all catalog service objects, ordered by category then name.

---

### Technicians

#### `GET /technicians`

```bash
curl http://localhost:3000/api/v1/technicians \
  -H "Authorization: Bearer $TOKEN"
```

**Response `200`**
```json
[
  { "id": 1, "name": "Amy", "is_available": true },
  { "id": 2, "name": "Cindy", "is_available": false }
]
```

---

#### `PATCH /technicians/:id/availability`

| Field | Type | Required |
|-------|------|----------|
| is_available | boolean | yes |

```bash
curl -X PATCH http://localhost:3000/api/v1/technicians/1/availability \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"is_available":false}'
```

**Response `200`** — updated technician object.

---

## Pricing

Pricing is computed server-side on every ticket response. No values are stored except `tip`.

| Field | Formula |
|-------|---------|
| `subtotal` | Sum of all `ticket_services.price` |
| `tax` | `subtotal × 0.085` (8.5%) |
| `total` | `subtotal + tax + tip` |

Prices on `ticket_services` are **snapshots** taken from the catalog at the time the service was added, so historical tickets are not affected by catalog price changes.

---

## Error Responses

All errors follow the same shape:

```json
{ "error": "Human-readable message" }
```

or for validation failures:

```json
{ "errors": ["Customer name can't be blank", "Status is not included in the list"] }
```

| HTTP Status | Meaning |
|-------------|---------|
| 400 | Bad request / validation error |
| 401 | Missing or invalid token |
| 404 | Record not found |
| 422 | Unprocessable entity |

---

## Endpoint Summary

```
POST   /api/v1/auth/login

GET    /api/v1/tickets
POST   /api/v1/tickets
GET    /api/v1/tickets/:id
PATCH  /api/v1/tickets/:id/status
POST   /api/v1/tickets/:id/checkout
POST   /api/v1/tickets/:id/combine

POST   /api/v1/tickets/:ticket_id/services
DELETE /api/v1/tickets/:ticket_id/services/:id
PATCH  /api/v1/tickets/:ticket_id/services/:id/technician

GET    /api/v1/customers
POST   /api/v1/customers
GET    /api/v1/customers/:id
PATCH  /api/v1/customers/:id

GET    /api/v1/catalog_services

GET    /api/v1/technicians
PATCH  /api/v1/technicians/:id/availability
```
