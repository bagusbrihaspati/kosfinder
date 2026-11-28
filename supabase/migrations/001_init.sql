-- Migration: 001_init.sql
-- Description: Inisialisasi tabel kos beserta aturan Row Level Security (RLS)

-- 1. Buat Tabel kos
CREATE TABLE IF NOT EXISTS public.kos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(10) NOT NULL CHECK (type IN ('putra', 'putri', 'campur')),
    price_per_month NUMERIC(12, 0) NOT NULL CHECK (price_per_month >= 100000 AND price_per_month <= 50000000),
    available_rooms INTEGER NOT NULL DEFAULT 0 CHECK (available_rooms >= 0),
    area VARCHAR(200) NOT NULL,
    address VARCHAR(200) NOT NULL,
    description VARCHAR(500),
    contact_number VARCHAR(15) NOT NULL,
    facility_wifi BOOLEAN NOT NULL DEFAULT FALSE,
    facility_ac BOOLEAN NOT NULL DEFAULT FALSE,
    facility_inside_bathroom BOOLEAN NOT NULL DEFAULT FALSE,
    facility_bed BOOLEAN NOT NULL DEFAULT FALSE,
    facility_motorcycle_parking BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Indeks untuk pencarian dan filter
CREATE INDEX IF NOT EXISTS idx_kos_owner_id ON public.kos(owner_id);
CREATE INDEX IF NOT EXISTS idx_kos_created_at ON public.kos(created_at DESC);

-- 2. Fungsi & Trigger untuk otomatis memperbarui updated_at
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_updated_at ON public.kos;
CREATE TRIGGER set_updated_at
BEFORE UPDATE ON public.kos
FOR EACH ROW
EXECUTE FUNCTION public.handle_updated_at();

-- 3. Aktifkan Row Level Security (RLS)
ALTER TABLE public.kos ENABLE ROW LEVEL SECURITY;

-- 4. Kebijakan Row Level Security (RLS)
-- Kebijakan 1: Akses baca publik (semua pengguna dan tamu dapat melihat katalog kos)
CREATE POLICY "Public users can view all kos"
ON public.kos
FOR SELECT
USING (true);

-- Kebijakan 2: Pemilik terautentikasi dapat menambahkan data kos baru miliknya
CREATE POLICY "Authenticated owners can insert own kos"
ON public.kos
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = owner_id);

-- Kebijakan 3: Pemilik hanya dapat memperbarui data kos miliknya sendiri
CREATE POLICY "Owners can update own kos"
ON public.kos
FOR UPDATE
TO authenticated
USING (auth.uid() = owner_id)
WITH CHECK (auth.uid() = owner_id);

-- Kebijakan 4: Pemilik hanya dapat menghapus data kos miliknya sendiri secara permanen
CREATE POLICY "Owners can delete own kos"
ON public.kos
FOR DELETE
TO authenticated
USING (auth.uid() = owner_id);

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT ON TABLE public.kos TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON TABLE public.kos TO authenticated;