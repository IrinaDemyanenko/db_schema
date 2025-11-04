CREATE TABLE categories (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(500) NOT NULL,
    parent_id BIGINT REFERENCES categories(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


CREATE TABLE category_closure (
    ancestor_id BIGINT NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    descendant_id BIGINT NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    depth INT NOT NULL CHECK (depth >= 0),
    PRIMARY KEY (ancestor_id, descendant_id)
);

CREATE INDEX idx_closure_ancestor_depth ON category_closure (ancestor_id, depth);
CREATE INDEX idx_closure_descendant_depth ON category_closure (descendant_id, depth);


CREATE TABLE products (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sku VARCHAR(64) UNIQUE NOT NULL,
    name TEXT NOT NULL,
    description TEXT,
    short_description VARCHAR(200),
    category_id BIGINT NOT NULL REFERENCES categories(id),
    remain_qty INTEGER NOT NULL DEFAULT 0 CHECK (remain_qty >= 0),
    price NUMERIC(12,2) NOT NULL CHECK (price >= 0),
    currency_code CHAR(3) NOT NULL DEFAULT 'RUB',
    is_active BOOLEAN NOT NULL DEFAULT true,
    is_deleted BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_products_category_id ON products (category_id);
CREATE INDEX idx_products_sku ON products (sku);


CREATE TABLE customers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL,
    phone VARCHAR(32) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    address TEXT,
    is_deleted BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (phone ~ '^\+?[0-9\s\-\(\)]+$'),
    CHECK (email ~ '^[^@]+@[^@]+\.[^@]+$')
);

CREATE INDEX idx_customers_name ON customers (name);
CREATE INDEX idx_customers_not_deleted ON customers (id)
WHERE is_deleted = false;


CREATE TYPE order_status AS ENUM (
    'cart_order', 'placed', 'paid', 'shipped', 'cancelled'
);

CREATE TABLE orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT REFERENCES customers(id) ON DELETE SET NULL,
    customer_name TEXT,
    status order_status NOT NULL DEFAULT 'cart_order',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    total_amount NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    currency_code CHAR(3) NOT NULL DEFAULT 'RUB',
    discount NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (discount >= 0),
    tax_rate NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (tax_rate >= 0),
    is_deleted BOOLEAN NOT NULL DEFAULT false
);

CREATE INDEX idx_orders_customer_created_at
ON orders (customer_id, created_at DESC);

CREATE INDEX idx_orders_status ON orders (status);

CREATE INDEX idx_orders_created_at ON orders (created_at DESC);

CREATE INDEX idx_orders_not_deleted ON orders (id)
WHERE is_deleted = false;


CREATE TABLE order_items (
  order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id BIGINT REFERENCES products(id) ON DELETE SET NULL,
  product_name TEXT NOT NULL,
  product_sku VARCHAR(64),
  product_price NUMERIC(12,2),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
  discount NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (discount >= 0),
  currency_code CHAR(3) NOT NULL DEFAULT 'RUB',
  is_deleted BOOLEAN NOT NULL DEFAULT false,
  PRIMARY KEY (order_id, product_id)
);

CREATE INDEX idx_order_items_product_id
ON order_items (product_id);

CREATE INDEX idx_order_items_not_deleted
ON order_items (order_id)
WHERE is_deleted = false;
