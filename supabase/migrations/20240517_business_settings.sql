
-- Create the business settings table
CREATE TABLE IF NOT EXISTS business_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  default_margin NUMERIC,
  default_tax NUMERIC,
  default_card_fee NUMERIC,
  default_shipping NUMERIC,
  include_shipping_default BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE
);

-- Enable Row-Level Security
ALTER TABLE business_settings ENABLE ROW LEVEL SECURITY;

-- Allow users to select only their own business settings
CREATE POLICY "Users can view their own business settings" ON business_settings
  FOR SELECT USING (auth.uid() = user_id);
  
-- Allow users to insert only their own business settings
CREATE POLICY "Users can create their own business settings" ON business_settings
  FOR INSERT WITH CHECK (auth.uid() = user_id);
  
-- Allow users to update only their own business settings
CREATE POLICY "Users can update their own business settings" ON business_settings
  FOR UPDATE USING (auth.uid() = user_id);

-- Create a trigger to update the updated_at column
CREATE OR REPLACE FUNCTION update_business_settings_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_business_settings_timestamp
BEFORE UPDATE ON business_settings
FOR EACH ROW
EXECUTE PROCEDURE update_business_settings_updated_at();

-- Create unique constraint for user_id (one settings record per user)
CREATE UNIQUE INDEX business_settings_user_id_idx ON business_settings (user_id);
