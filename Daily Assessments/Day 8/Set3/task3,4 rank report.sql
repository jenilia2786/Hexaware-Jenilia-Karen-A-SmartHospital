
USE retail_db;

-- Task 3: Ranking products by sales within each category

WITH product_sales AS
(
    SELECT
        p.product_id,
        p.product_name,
        p.category_id,
        SUM(ol.quantity * ol.price) AS total_sales
    FROM products p
    JOIN order_lines ol
        ON p.product_id = ol.product_id
    GROUP BY
        p.product_id,
        p.product_name,
        p.category_id
),

ranked_products AS
(
    SELECT
        product_id,
        product_name,
        category_id,
        total_sales,

        ROW_NUMBER() OVER(
            PARTITION BY category_id
            ORDER BY total_sales DESC
        ) AS sales_rank

    FROM product_sales
)

SELECT *
FROM ranked_products
WHERE sales_rank <= 3
ORDER BY category_id, sales_rank;


-- Task 4: Month-on-month sales using LEAD and LAG

WITH monthly_sales AS
(
    SELECT
        ol.product_id,
        p.product_name,
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(ol.quantity * ol.price) AS total_sales
    FROM orders o
    JOIN order_lines ol
        ON o.order_id = ol.order_id
    JOIN products p
        ON ol.product_id = p.product_id
    GROUP BY
        ol.product_id,
        p.product_name,
        DATE_FORMAT(o.order_date, '%Y-%m')
)

SELECT
    product_id,
    product_name,
    sales_month,
    total_sales,

    LAG(total_sales) OVER(
        PARTITION BY product_id
        ORDER BY sales_month
    ) AS previous_month_sales,

    LEAD(total_sales) OVER(
        PARTITION BY product_id
        ORDER BY sales_month
    ) AS next_month_sales

FROM monthly_sales
ORDER BY product_id, sales_month;
