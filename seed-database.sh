#!/bin/bash

echo "Seeding database with sample products..."

# Array of sample products
products=(
  '{"name":"Smartphone","description":"Latest Android smartphone with 128GB storage","price":699.99,"stock_quantity":10,"category":"Electronics"}'
  '{"name":"Running Shoes","description":"Comfortable running shoes for daily exercise","price":129.99,"stock_quantity":25,"category":"Sports"}'
  '{"name":"Office Chair","description":"Ergonomic office chair with lumbar support","price":299.99,"stock_quantity":8,"category":"Furniture"}'
  '{"name":"Bluetooth Speaker","description":"Portable wireless speaker with excellent sound quality","price":59.99,"stock_quantity":15,"category":"Electronics"}'
  '{"name":"Water Bottle","description":"Stainless steel insulated water bottle 32oz","price":24.99,"stock_quantity":30,"category":"Sports"}'
)

# Add each product
for product in "${products[@]}"; do
  echo "Adding product: $(echo "$product" | cut -c1-50)..."
  curl -X POST http://localhost/api/products/ \
    -H "Content-Type: application/json" \
    -d "$product" \
    -w "\nStatus: %{http_code}\n\n"
  sleep 1
done

echo "Database seeding complete!"
echo "Total products in database:"
curl -s http://localhost/api/products/ | grep -o '"id":[0-9]*' | wc -l