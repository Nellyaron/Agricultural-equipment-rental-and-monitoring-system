-- Create ENUM types
CREATE TYPE user_role AS ENUM ('farmer', 'company');
CREATE TYPE rental_status AS ENUM ('pending', 'approved', 'active', 'completed', 'cancelled');
CREATE TYPE payment_status AS ENUM ('pending', 'completed', 'failed', 'refunded');

-- Users table
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT auth.uid(),
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  phone TEXT NOT NULL,
  location TEXT,
  business_license_number TEXT,
  role user_role NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Equipment table
CREATE TABLE equipment (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  type TEXT NOT NULL,
  description TEXT NOT NULL,
  image_url TEXT,
  price_per_acre DECIMAL(10, 2) NOT NULL,
  is_available BOOLEAN DEFAULT TRUE,
  company_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  location TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Rentals table
CREATE TABLE rentals (
  id BIGSERIAL PRIMARY KEY,
  farmer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  equipment_id BIGSERIAL NOT NULL REFERENCES equipment(id) ON DELETE CASCADE,
  start_date TIMESTAMP WITH TIME ZONE NOT NULL,
  end_date TIMESTAMP WITH TIME ZONE NOT NULL,
  area_in_acres DECIMAL(10, 2) NOT NULL,
  total_cost DECIMAL(10, 2) NOT NULL,
  status rental_status DEFAULT 'pending',
  payment_status payment_status DEFAULT 'pending',
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Payments table
CREATE TABLE payments (
  id BIGSERIAL PRIMARY KEY,
  rental_id BIGSERIAL NOT NULL REFERENCES rentals(id) ON DELETE CASCADE,
  amount DECIMAL(10, 2) NOT NULL,
  status payment_status NOT NULL,
  payment_method TEXT,
  transaction_id TEXT UNIQUE,
  paid_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Ratings/Reviews table
CREATE TABLE reviews (
  id BIGSERIAL PRIMARY KEY,
  rental_id BIGSERIAL NOT NULL REFERENCES rentals(id) ON DELETE CASCADE,
  reviewer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  rating INTEGER CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Enable Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE equipment ENABLE ROW LEVEL SECURITY;
ALTER TABLE rentals ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

-- Create policies for users
CREATE POLICY "Users can insert their own profile" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can view their own profile" ON users
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile" ON users
  FOR UPDATE USING (auth.uid() = id);

-- Create policies for equipment
CREATE POLICY "Anyone can view available equipment" ON equipment
  FOR SELECT USING (true);

CREATE POLICY "Companies can insert their own equipment" ON equipment
  FOR INSERT WITH CHECK (auth.uid() = company_id);

CREATE POLICY "Companies can update their own equipment" ON equipment
  FOR UPDATE USING (auth.uid() = company_id);

CREATE POLICY "Companies can delete their own equipment" ON equipment
  FOR DELETE USING (auth.uid() = company_id);

-- Create policies for rentals
CREATE POLICY "Users can view their rentals" ON rentals
  FOR SELECT USING (
    auth.uid() = farmer_id OR 
    auth.uid() IN (SELECT company_id FROM equipment WHERE equipment.id = rentals.equipment_id)
  );

CREATE POLICY "Farmers can create rentals" ON rentals
  FOR INSERT WITH CHECK (auth.uid() = farmer_id);

CREATE POLICY "Users can update their rentals" ON rentals
  FOR UPDATE USING (
    auth.uid() = farmer_id OR 
    auth.uid() IN (SELECT company_id FROM equipment WHERE equipment.id = rentals.equipment_id)
  );

-- Create policies for payments
CREATE POLICY "Users can view their payments" ON payments
  FOR SELECT USING (
    auth.uid() IN (
      SELECT farmer_id FROM rentals WHERE rentals.id = payments.rental_id
    ) OR
    auth.uid() IN (
      SELECT company_id FROM equipment 
      WHERE equipment.id IN (SELECT equipment_id FROM rentals WHERE rentals.id = payments.rental_id)
    )
  );

CREATE POLICY "Users can create payments for their rentals" ON payments
  FOR INSERT WITH CHECK (
    auth.uid() IN (SELECT farmer_id FROM rentals WHERE rentals.id = payments.rental_id)
  );

-- Create policies for reviews
CREATE POLICY "Anyone can view reviews" ON reviews
  FOR SELECT USING (true);

CREATE POLICY "Users can create reviews for completed rentals" ON reviews
  FOR INSERT WITH CHECK (
    auth.uid() IN (SELECT farmer_id FROM rentals WHERE rentals.id = reviews.rental_id) AND
    'completed' = (SELECT status FROM rentals WHERE rentals.id = reviews.rental_id)
  );

-- Create indexes for better performance
CREATE INDEX idx_equipment_company_id ON equipment(company_id);
CREATE INDEX idx_equipment_is_available ON equipment(is_available);
CREATE INDEX idx_rentals_farmer_id ON rentals(farmer_id);
CREATE INDEX idx_rentals_equipment_id ON rentals(equipment_id);
CREATE INDEX idx_rentals_status ON rentals(status);
CREATE INDEX idx_payments_rental_id ON payments(rental_id);
CREATE INDEX idx_payments_status ON payments(status);
CREATE INDEX idx_reviews_rental_id ON reviews(rental_id);
