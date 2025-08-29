-- SQL script to create the contact_submissions table in Supabase
-- Run this in your Supabase SQL editor (Database > SQL Editor)

CREATE TABLE IF NOT EXISTS contact_submissions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    subject TEXT NOT NULL,
    message TEXT NOT NULL,
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create an index on submitted_at for better query performance
CREATE INDEX IF NOT EXISTS idx_contact_submissions_submitted_at 
ON contact_submissions(submitted_at DESC);

-- Enable Row Level Security (RLS)
ALTER TABLE contact_submissions ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Allow anonymous inserts" ON contact_submissions;
DROP POLICY IF EXISTS "Allow authenticated reads" ON contact_submissions;
DROP POLICY IF EXISTS "Allow authenticated updates" ON contact_submissions;
DROP POLICY IF EXISTS "Allow authenticated deletes" ON contact_submissions;

-- Create a policy that allows anonymous inserts (for the contact form)
CREATE POLICY "Enable insert for anonymous users" ON contact_submissions
FOR INSERT 
TO anon 
WITH CHECK (true);

-- Create a policy that allows public inserts (backup policy)
CREATE POLICY "Enable insert for all users" ON contact_submissions
FOR INSERT 
TO public 
WITH CHECK (true);

-- Create a policy for authenticated users to read all contact submissions
CREATE POLICY "Enable read for authenticated users" ON contact_submissions
FOR SELECT 
TO authenticated 
USING (true);

-- Optional: Create policies for authenticated users to update/delete submissions
CREATE POLICY "Enable update for authenticated users" ON contact_submissions
FOR UPDATE 
TO authenticated 
USING (true);

CREATE POLICY "Enable delete for authenticated users" ON contact_submissions
FOR DELETE 
TO authenticated 
USING (true);