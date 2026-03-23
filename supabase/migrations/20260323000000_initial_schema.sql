-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==========================================
-- 1. Profiles
-- ==========================================
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  username TEXT UNIQUE,
  full_name TEXT NOT NULL,
  vehicle_plate_number TEXT UNIQUE,
  vehicle_class TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================================
-- 2. Toll Gates
-- ==========================================
CREATE TABLE toll_gates (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  gate_name TEXT NOT NULL,
  km_marker FLOAT NOT NULL,
  is_open BOOLEAN DEFAULT FALSE,
  latitude FLOAT NOT NULL,
  longitude FLOAT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================================
-- 3. Wallets
-- ==========================================
CREATE TABLE wallets (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  balance NUMERIC(10, 2) DEFAULT 0.00 CHECK (balance >= 0),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================================
-- 4. Trips
-- ==========================================
CREATE TABLE trips (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  entry_gate_id UUID NOT NULL REFERENCES toll_gates(id),
  exit_gate_id UUID REFERENCES toll_gates(id),
  entry_time TIMESTAMPTZ DEFAULT NOW(),
  exit_time TIMESTAMPTZ,
  toll_fee NUMERIC(10, 2),
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'completed', 'cancelled'))
);

-- ==========================================
-- 5. Transactions
-- ==========================================
CREATE TABLE transactions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  wallet_id UUID NOT NULL REFERENCES wallets(id) ON DELETE CASCADE,
  trip_id UUID REFERENCES trips(id) ON DELETE SET NULL,
  amount NUMERIC(10, 2) NOT NULL,
  transaction_type TEXT NOT NULL CHECK (transaction_type IN ('toll_payment', 'wallet_topup')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================================
-- 6. Toll Rates
-- ==========================================
CREATE TABLE toll_rates (
  id SERIAL PRIMARY KEY,
  vehicle_class TEXT UNIQUE NOT NULL,
  rate_per_km NUMERIC(10, 2) NOT NULL
);


-- ==========================================
-- ROW LEVEL SECURITY (RLS)
-- ==========================================
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE toll_gates ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE trips ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE toll_rates ENABLE ROW LEVEL SECURITY;

-- Profiles: Users can view and update their own profile
CREATE POLICY "Users can view their own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

-- Toll Gates: Authenticated users can read toll gates
CREATE POLICY "Users can read toll gates" ON toll_gates
  FOR SELECT TO authenticated USING (true);

-- (Requires a separate admin function/trigger to update is_open via backend/esp32)

-- Wallets: Users can view their own wallet
CREATE POLICY "Users can view their own wallet" ON wallets
  FOR SELECT USING (auth.uid() = user_id);

-- Trips: Users can view, create, and update their own trips
CREATE POLICY "Users can view their own trips" ON trips
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own trips" ON trips
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own trips" ON trips
  FOR UPDATE USING (auth.uid() = user_id);

-- Transactions: Users can view their own transactions via wallet_id
CREATE POLICY "Users can view their own transactions" ON transactions
  FOR SELECT USING (
    wallet_id IN (SELECT id FROM wallets WHERE user_id = auth.uid())
  );

-- Toll Rates: Authenticated users can read toll rates
CREATE POLICY "Users can read toll rates" ON toll_rates
  FOR SELECT TO authenticated USING (true);


-- ==========================================
-- TRIGGERS & FUNCTIONS
-- ==========================================

-- Function to handle new user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, email, username, full_name, vehicle_plate_number, vehicle_class)
  VALUES (
    new.id,
    new.email,
    new.raw_user_meta_data->>'username',
    COALESCE(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', 'Unknown User'),
    new.raw_user_meta_data->>'vehicle_plate_number',
    new.raw_user_meta_data->>'vehicle_class'
  );
  
  -- Auto-create wallet for the new user
  INSERT INTO public.wallets (user_id, balance)
  VALUES (new.id, 0.00);

  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to perfectly sync email updates
CREATE OR REPLACE FUNCTION public.handle_update_user()
RETURNS trigger AS $$
BEGIN
  UPDATE public.profiles
  SET email = new.email
  WHERE id = new.id;
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger on auth.users
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

CREATE TRIGGER on_auth_user_updated
  AFTER UPDATE OF email ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_update_user();

-- ==========================================
-- AUTHENTICATION HELPERS
-- ==========================================

-- Function to allow looking up an email by username for login
CREATE OR REPLACE FUNCTION public.get_email_by_username(p_username TEXT)
RETURNS TEXT AS $$
DECLARE
  v_email TEXT;
BEGIN
  SELECT email INTO v_email
  FROM auth.users
  JOIN public.profiles ON auth.users.id = profiles.id
  WHERE profiles.username = p_username;
  
  RETURN v_email;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
