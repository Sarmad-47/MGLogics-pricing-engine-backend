# Rails Backend API (Products + Pricing Rules + Sidekiq)

This is a **Ruby on Rails API backend** that provides:
- **Products CRUD** (create, list, update, delete)
- **Pricing Rules CRUD** (create, list, update, delete)
- **Apply Pricing Rules** (runs as a background job via **Sidekiq** and updates `proposed_price`)
- **Logging** when rules are applied (timestamp + affected products count)

> **Pricing Rules Logic:**
> - A product may match multiple rules
> - **Only ONE rule is applied**
> - **Highest priority wins** (priority `1` is highest)
> - If no rule matches, the price remains unchanged (base stays as-is)

---

## Requirements

Make sure you have these installed and running locally:

- Ruby + Bundler
- Rails
- PostgreSQL
- **Redis** (required for Sidekiq)

---

## Setup

From the backend project root:

### 1. Install dependencies
```bash
bundle install
```

### 2. Setup database
```bash
rails db:create
rails db:migrate
```

### 3. Start Redis (Terminal 1)
```bash
redis-server
```

### 4. Start Rails API (Terminal 2)
```bash
rails s
```

### 5. Start Sidekiq (Terminal 3)
```bash
bundle exec sidekiq
```

---

## API Endpoints

### Products

- **GET** `/products` - List all products
- **GET** `/products/:id` - Get a single product
- **POST** `/products` - Create a new product
- **PUT/PATCH** `/products/:id` - Update a product
- **DELETE** `/products/:id` - Delete a product

### Pricing Rules

- **GET** `/pricing_rules` - List all pricing rules
- **POST** `/pricing_rules` - Create a new pricing rule
- **PUT/PATCH** `/pricing_rules/:id` - Update a pricing rule
- **DELETE** `/pricing_rules/:id` - Delete a pricing rule

### Apply Pricing Rules (Background Job)

- **POST** `/pricing_rules/apply`

This enqueues a Sidekiq job that:
- Loads active pricing rules
- Picks the single highest-priority matching rule per product
- Updates `proposed_price` for affected products
- Writes a log entry (timestamp + affected products count)
- Uses a DB transaction to avoid partial updates if the job fails midway