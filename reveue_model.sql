/*payment behaviour and revenue risk*/
/*Which payment methods drive the most GMV
Dependence on specific payment types*/
SELECT
    p.payment_type,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS gmv,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM ecommerce.olist_order_payments_dataset p
JOIN ecommerce.olist_orders_dataset o
    ON p.order_id = o.order_id
JOIN ecommerce.olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY gmv DESC;
/*Shows customer purchasing behavior*/
SELECT
    p.payment_type,
    ROUND(
        SUM(oi.price + oi.freight_value) /
        COUNT(DISTINCT o.order_id), 2
    ) AS avg_order_value
FROM ecommerce.olist_order_payments_dataset p
JOIN ecommerce.olist_orders_dataset o
    ON p.order_id = o.order_id
JOIN ecommerce.olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY avg_order_value DESC;

/*Installments vs Order Value{helps decide whether installment encourage higher spending
value}*/
SELECT
    CASE
        WHEN p.payment_installments = 1 THEN 'Single Payment'
        ELSE 'Installments'
    END AS payment_mode,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        AVG(oi.price + oi.freight_value), 2
    ) AS avg_item_value
FROM ecommerce.olist_order_payments_dataset p
JOIN ecommerce.olist_orders_dataset o
    ON p.order_id = o.order_id
JOIN ecommerce.olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY payment_mode;
/*revenue risk{cancellation by payment method}*/
SELECT
    p.payment_type,
    COUNT(DISTINCT o.order_id) AS cancelled_orders
FROM ecommerce.olist_order_payments_dataset p
JOIN ecommerce.olist_orders_dataset o
    ON p.order_id = o.order_id
WHERE o.order_status = 'canceled'
GROUP BY p.payment_type
ORDER BY cancelled_orders DESC;

/*payment method success rate*/
SELECT
    p.payment_type,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(
        CASE
            WHEN o.order_status = 'delivered' THEN 1
            ELSE 0
        END
    ) AS successful_orders,
    ROUND(
        SUM(
            CASE
                WHEN o.order_status = 'delivered' THEN 1
                ELSE 0
            END
        ) / COUNT(DISTINCT o.order_id) * 100, 2
    ) AS success_rate_pct
FROM ecommerce.olist_order_payments_dataset p
JOIN ecommerce.olist_orders_dataset o
   ON p.order_id = o.order_id
GROUP BY p.payment_type
ORDER BY success_rate_pct DESC;

/*estimated revenue loss due to cancellation*/
SELECT
    ROUND(SUM(oi.price + oi.freight_value), 2) AS cancelled_gmv
FROM ecommerce.olist_orders_dataset o
JOIN ecommerce.olist_order_items_dataset oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'canceled';



