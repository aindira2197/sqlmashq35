CREATE TABLE IF NOT EXISTS ShippingLogs (
    shipment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    status ENUM('PENDING', 'SHIPPED', 'DELIVERED', 'RETURNED'),
    carrier_name VARCHAR(100),
    tracking_number VARCHAR(50),
    estimated_delivery DATE,
    actual_delivery DATE,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

SELECT 
    sl.carrier_name,
    COUNT(*) AS total_shipments,
    AVG(DATEDIFF(sl.actual_delivery, o.order_date)) AS avg_delivery_days,
    SUM(CASE WHEN sl.actual_delivery > sl.estimated_delivery THEN 1 ELSE 0 END) AS delayed_shipments,
    ROUND((SUM(CASE WHEN sl.actual_delivery <= sl.estimated_delivery THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS on_time_percentage
FROM ShippingLogs sl
JOIN Orders o ON sl.order_id = o.order_id
WHERE sl.status = 'DELIVERED'
GROUP BY sl.carrier_name
HAVING total_shipments > 5
ORDER BY on_time_percentage DESC;
