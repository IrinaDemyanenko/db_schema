-- Получение информации о сумме товаров заказанных под
-- каждого клиента (Наименование клиента, сумма).
SELECT
  COALESCE(o.customer_name, 'Неизвестный клиент') AS customer_name,
  SUM(oi.quantity * oi.unit_price) AS total_sum
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
WHERE o.is_deleted = false
  AND oi.is_deleted = false
GROUP BY o.customer_id, o.customer_name
ORDER BY total_sum DESC;



-- Найти количество дочерних элементов первого уровня
-- вложенности для категорий номенклатуры.
SELECT
  c.id AS category_id,
  c.name AS category_name,
  COUNT(cc.descendant_id) AS children_count
FROM categories c
LEFT JOIN category_closure cc
  ON cc.ancestor_id = c.id AND cc.depth = 1
GROUP BY c.id, c.name
ORDER BY c.id;
