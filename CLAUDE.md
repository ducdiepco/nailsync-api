# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Start PostgreSQL (Postgres.app, once per boot)
/Applications/Postgres.app/Contents/Versions/15/bin/pg_ctl \
  -D ~/Library/Application\ Support/Postgres/var-15 \
  -l /tmp/postgres.log start

# Start the server
/opt/homebrew/Cellar/ruby/3.3.6/bin/bundle exec rails s -p 3000

# Database
bundle exec rails db:create db:migrate
bundle exec rails db:seed          # owner + 8 technicians + 31 services
bundle exec rails db:migrate:status

# Rails console
bundle exec rails console

# Routes
bundle exec rails routes

# Run tests (none yet, but this is the command)
bundle exec rails test
```

## Architecture

Rails 8.1 API-only app. No views, no assets, no sessions.

```
app/
├── controllers/api/v1/
│   ├── base_controller.rb          — JWT authenticate! before_action
│   ├── auth_controller.rb          — POST /auth/login → JWT token
│   ├── tickets_controller.rb       — CRUD + status, checkout, combine
│   ├── ticket_services_controller.rb — add/remove/assign-technician
│   ├── customers_controller.rb     — CRUD
│   ├── catalog_services_controller.rb — index only (read-only catalog)
│   └── technicians_controller.rb   — index + availability toggle
├── models/
│   ├── owner.rb            — has_secure_password, email unique
│   ├── ticket.rb           — status constants, subtotal/tax/total methods
│   ├── ticket_service.rb   — price snapshot, optional technician FK
│   ├── customer.rb         — full_name helper
│   ├── technician.rb
│   └── catalog_service.rb  — category validation (NAILS/WAXING/FACIAL/MASSAGE)
├── serializers/            — Plain Ruby classes, no gem; call .as_json on instances
│   ├── ticket_serializer.rb          — includes computed subtotal/tax/total
│   ├── ticket_service_serializer.rb
│   ├── customer_serializer.rb        — includes full_name
│   ├── catalog_service_serializer.rb
│   └── technician_serializer.rb
└── services/
    └── json_web_token.rb   — encode/decode JWT; 24h expiry; uses secret_key_base
```

### Request lifecycle

```
HTTP Request → routes.rb → Api::V1::BaseController#authenticate!
                         → concrete controller action
                         → render json: XxxSerializer.new(record).as_json
```

### Auth

- `POST /api/v1/auth/login` is the only public endpoint.
- All others call `authenticate!` in `BaseController`, which decodes the `Authorization: Bearer <token>` header and sets `@current_owner`.
- Tokens are JWTs signed with `Rails.application.secret_key_base`, 24h expiry.

### Key design decisions

- **No serializer gem** — plain Ruby classes in `app/serializers/` return hashes. Add fields by editing the relevant serializer.
- **Price snapshots** — when a catalog service is added to a ticket, `service_name`, `price`, and `duration_minutes` are copied onto the `ticket_service` row. Catalog price changes don't affect existing tickets.
- **Computed pricing** — `subtotal`, `tax` (8.5%), and `total` are methods on `Ticket`, not stored columns. They appear in every ticket JSON response.
- **Atomic combine** — `TicketsController#combine` uses `ActiveRecord::Base.transaction` to move services and cancel the source ticket together.
- **Cascade delete** — `ticket_services` has `ON DELETE CASCADE` on `ticket_id`; deleting a ticket removes all its services automatically.
- **CORS** — `config/initializers/cors.rb` allows all origins (`*`). Restrict to a specific IP/domain before deploying.

### Status constants

Defined in `app/models/ticket.rb`:

```ruby
STATUSES           = %w[WAITING ASSIGNED IN_PROGRESS READY_FOR_PAYMENT PAID CANCELLED]
COMBINABLE_STATUSES = %w[WAITING ASSIGNED IN_PROGRESS READY_FOR_PAYMENT]
```

## Android App (companion project)

The Android app lives at `~/AndroidStudioProjects/NailSync/`. Both apps share the same domain. **Any feature that touches data must be applied to both.** See `CLAUDE.md` in the Android project for the full sync checklist.

### Schema mapping (Rails → Android)

| Rails | Android (Room) |
|---|---|
| `tickets` / `Ticket` | `TicketEntity` |
| `ticket_services` / `TicketService` | `TicketServiceEntity` |
| `customers` / `Customer` | `CustomerEntity` |
| `technicians` / `Technician` | `TechnicianEntity` |
| `catalog_services` / `CatalogService` | `ServiceEntity` |
| `Ticket::STATUSES` | `TicketStatus` enum |
| `Ticket#subtotal/tax/total` methods | `Ticket.subtotal/tax/total` computed properties |
| `db/seeds.rb` | `DataSeeder.kt` |

### Adding a new feature

1. Add a migration: `bundle exec rails generate migration AddXxxToYyy`
2. Update the model (validations, associations)
3. Update the serializer to include the new field
4. Add the controller action and route if it's a new operation
5. Run `bundle exec rails db:migrate`
6. Apply the equivalent change in the Android project
