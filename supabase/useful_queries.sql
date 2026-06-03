-- Alternative Query Examples for Supabase

-- Get equipment availability by date range
SELECT e.*, 
  COUNT(r.id) as active_rentals
FROM equipment e
LEFT JOIN rentals r ON e.id = r.equipment_id 
  AND r.status IN ('approved', 'active')
  AND r.start_date <= $2 
  AND r.end_date >= $1
WHERE e.is_available = true
GROUP BY e.id
ORDER BY e.created_at DESC;

-- Get equipment earnings summary for a company
SELECT 
  e.id,
  e.name,
  COUNT(r.id) as total_rentals,
  SUM(r.total_cost) as total_revenue,
  AVG(EXTRACT(EPOCH FROM (r.end_date - r.start_date))/86400) as avg_rental_days
FROM equipment e
LEFT JOIN rentals r ON e.id = r.equipment_id AND r.status = 'completed'
WHERE e.company_id = $1
GROUP BY e.id, e.name
ORDER BY total_revenue DESC;

-- Get farmer spending history with equipment details
SELECT 
  r.id,
  e.name as equipment_name,
  u.name as company_name,
  r.start_date,
  r.end_date,
  r.total_cost,
  r.status,
  AVG(rev.rating) as average_rating
FROM rentals r
JOIN equipment e ON r.equipment_id = e.id
JOIN users u ON e.company_id = u.id
LEFT JOIN reviews rev ON r.id = rev.rental_id
WHERE r.farmer_id = $1
GROUP BY r.id, e.name, u.name, r.start_date, r.end_date, r.total_cost, r.status
ORDER BY r.created_at DESC;

-- Get high-rated equipment
SELECT 
  e.*,
  COUNT(rev.id) as total_reviews,
  AVG(rev.rating) as average_rating
FROM equipment e
LEFT JOIN rentals r ON e.id = r.equipment_id
LEFT JOIN reviews rev ON r.id = rev.rental_id
WHERE e.is_available = true
GROUP BY e.id
HAVING COUNT(rev.id) > 0 AND AVG(rev.rating) >= 4.0
ORDER BY average_rating DESC;

-- Get monthly revenue for a company
SELECT 
  DATE_TRUNC('month', r.created_at)::DATE as month,
  COUNT(r.id) as rental_count,
  SUM(r.total_cost) as total_revenue,
  AVG(r.total_cost) as avg_rental_cost
FROM rentals r
JOIN equipment e ON r.equipment_id = e.id
WHERE e.company_id = $1 AND r.status = 'completed'
GROUP BY DATE_TRUNC('month', r.created_at)
ORDER BY month DESC;

-- Find equipment that hasn't been rented recently
SELECT 
  e.*,
  MAX(r.end_date) as last_rental_date,
  (NOW() - MAX(r.end_date))::interval as days_since_rental
FROM equipment e
LEFT JOIN rentals r ON e.id = r.equipment_id AND r.status = 'completed'
WHERE e.company_id = $1
GROUP BY e.id
HAVING MAX(r.end_date) IS NULL OR (NOW() - MAX(r.end_date)) > '30 days'::interval
ORDER BY days_since_rental DESC;

-- Get payment summary by status
SELECT 
  status,
  COUNT(*) as count,
  SUM(amount) as total_amount
FROM payments
WHERE rental_id IN (
  SELECT id FROM rentals WHERE farmer_id = $1
)
GROUP BY status;

-- Get farmers with highest spending
SELECT 
  u.id,
  u.name,
  u.email,
  COUNT(r.id) as rental_count,
  SUM(r.total_cost) as total_spent,
  AVG(r.total_cost) as avg_rental_cost
FROM rentals r
JOIN users u ON r.farmer_id = u.id
WHERE r.status = 'completed'
GROUP BY u.id, u.name, u.email
ORDER BY total_spent DESC
LIMIT 10;

-- Get companies with highest earnings
SELECT 
  u.id,
  u.name,
  u.email,
  COUNT(DISTINCT e.id) as equipment_count,
  COUNT(r.id) as total_rentals,
  SUM(r.total_cost) as total_revenue
FROM users u
LEFT JOIN equipment e ON u.id = e.company_id
LEFT JOIN rentals r ON e.id = r.equipment_id AND r.status = 'completed'
WHERE u.role = 'company'
GROUP BY u.id, u.name, u.email
ORDER BY total_revenue DESC;

-- Find duplicate equipment (similar name/type from same company)
SELECT 
  e1.id as equipment_1,
  e2.id as equipment_2,
  e1.name,
  e1.type,
  e1.company_id
FROM equipment e1
JOIN equipment e2 ON e1.company_id = e2.company_id 
  AND LOWER(e1.name) = LOWER(e2.name)
  AND LOWER(e1.type) = LOWER(e2.type)
  AND e1.id < e2.id
WHERE e1.company_id = $1;
