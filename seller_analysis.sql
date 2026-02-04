/*2.seller performance
Is GMV dependent on a small group of sellers, and how does seller quality impact revenue.
Understand how dependent GMV is on top sellers and how seller quality impacts revenue sustainability*/
SELECT
    s.seller_id,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS seller_gmv,
    COUNT(DISTINCT oi.order_id) AS total_orders
FROM ecommerce.olist_seller_dataset s
JOIN ecommerce.olist_order_items_dataset oi
    ON s.seller_id = oi.seller_id
JOIN ecommerce.olist_orders_dataset o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id
ORDER BY seller_gmv DESC; /*top revenue sellers*/
/*quantify revenue concentration risk in the seller base*/
WITH seller_gmv AS (
    SELECT
        s.seller_id,
        SUM(oi.price + oi.freight_value) AS gmv
    FROM ecommerce.olist_seller_dataset s
    JOIN ecommerce.olist_order_items_dataset oi
        ON s.seller_id = oi.seller_id
    JOIN ecommerce.olist_orders_dataset o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_id
),
ranked_sellers AS (
    SELECT
        seller_id,
        gmv,
        NTILE(10) OVER (ORDER BY gmv DESC) AS seller_decile
    FROM seller_gmv
)
SELECT
    CASE
        WHEN seller_decile = 1 THEN 'Top 10% Sellers'
        ELSE 'Bottom 90% Sellers'
    END AS seller_group,
    ROUND(SUM(gmv), 2) AS group_gmv,
    ROUND(SUM(gmv) / SUM(SUM(gmv)) OVER () * 100, 2) AS gmv_share_pct
FROM ranked_sellers
GROUP BY seller_group;
/*show high gmv sellers have high quality or not*/
WITH seller_reviews AS (
    SELECT
        oi.seller_id,
        AVG(r.review_score) AS avg_review_score
    FROM ecommerce.olist_order_items_dataset oi
    JOIN ecommerce.olist_order_reviews_dataset r
        ON oi.order_id = r.order_id
    JOIN ecommerce.olist_orders_dataset o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
),
seller_gmv AS (
    SELECT
        seller_id,
        SUM(price + freight_value) AS gmv
    FROM ecommerce.olist_order_items_dataset
    GROUP BY seller_id
)
SELECT
    g.seller_id,
    ROUND(g.gmv, 2) AS seller_gmv,
    ROUND(r.avg_review_score, 2) AS avg_review_score
FROM seller_gmv g
LEFT JOIN seller_reviews r
    ON g.seller_id = r.seller_id
ORDER BY seller_gmv DESC;
/*sellers damaging customer experience*/
SELECT
    oi.seller_id,
    COUNT(*) AS total_orders,
    SUM(
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date THEN 1
            ELSE 0
        END
    ) AS late_orders,
    ROUND(
        SUM(
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date THEN 1
                ELSE 0
            END
        ) / COUNT(*) * 100, 2
    ) AS late_delivery_rate_pct
FROM ecommerce.olist_order_items_dataset oi
JOIN ecommerce.olist_orders_dataset o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id
ORDER BY late_delivery_rate_pct DESC;
/*a seller risk segmentation combining revenue, customer reviews, and delivery performance.*/
WITH seller_metrics AS (
    SELECT
        oi.seller_id,
        SUM(oi.price + oi.freight_value) AS gmv,
        AVG(r.review_score) AS avg_review_score,
        AVG(
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date THEN 1
                ELSE 0
            END
        ) AS late_rate
    FROM ecommerce.olist_order_items_dataset oi
    JOIN ecommerce.olist_orders_dataset o
        ON oi.order_id = o.order_id
    LEFT JOIN ecommerce.olist_order_reviews_dataset r
        ON oi.order_id = r.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
)
SELECT
    seller_id,
    ROUND(gmv, 2) AS gmv,
    ROUND(avg_review_score, 2) AS avg_review_score,
    ROUND(late_rate * 100, 2) AS late_delivery_pct,
    CASE
        WHEN gmv > 100000 AND avg_review_score >= 4 AND late_rate < 0.1
            THEN 'High Value – Low Risk'
        WHEN gmv > 100000 AND (avg_review_score < 4 OR late_rate >= 0.1)
            THEN 'High Value – High Risk'
        ELSE 'Standard Seller'
    END AS seller_segment
FROM seller_metrics
ORDER BY gmv DESC;




