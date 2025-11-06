// Здесь описана БД в упрощённом варианте, для сервиса https://dbdiagram.io/d
// Данный сервис помогает создать красивую схему таблиц и связей,
// для удобства обсуждения с командой.

Table categories {
  id bigint [pk, increment]
  name varchar(500)
  parent_id bigint [ref: > categories.id]
  created_at timestamptz
  updated_at timestamptz
}


Table category_closure {
  ancestor_id bigint [ref: > categories.id]
  descendant_id bigint [ref: > categories.id]
  depth int
}


Table products {
  id bigint [pk, increment]
  sku varchar(64) [unique]
  name text
  description text
  short_description varchar(200)
  category_id bigint [ref: > categories.id]
  remain_qty int
  price numeric(12,2)
  currency_code char(3)
  is_active boolean
  is_deleted boolean
  created_at timestamptz
  updated_at timestamptz
}


Table customers {
  id bigint [pk, increment]
  name text
  phone varchar(32) [unique]
  email varchar(255) [unique]
  address text
  is_deleted boolean
  created_at timestamptz
  updated_at timestamptz
}


Table orders {
  id bigint [pk, increment]
  customer_id bigint [ref: > customers.id]
  customer_name text
  status varchar(20)
  created_at timestamptz
  updated_at timestamptz
  total_amount numeric(12,2)
  currency_code char(3)
  discount numeric(5,2)
  tax_rate numeric(5,2)
  is_deleted boolean
}


Table order_items {
  order_id bigint [ref: > orders.id]
  product_id bigint [ref: > products.id]
  product_name text
  product_sku varchar(64)
  product_price numeric(12,2)
  quantity int
  unit_price numeric(12,2)
  discount numeric(5,2)
  currency_code char(3)
  is_deleted boolean
  indexes {
    (order_id, product_id) [pk]
  }
}
