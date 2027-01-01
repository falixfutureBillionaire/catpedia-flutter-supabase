-- =============================================================
-- CatPedia — Supabase PostgreSQL Schema & Seed Data
-- Tugas II Pemrograman Mobile II (Flutter + Riverpod + Supabase)
-- Jalankan seluruh skrip ini di: Supabase Dashboard -> SQL Editor
-- =============================================================

-- 1. Tabel Katalog Ras Kucing
CREATE TABLE IF NOT EXISTS public.cat_breeds (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  origin TEXT NOT NULL,
  temperament TEXT NOT NULL,
  care_level TEXT NOT NULL CHECK (care_level IN ('Mudah', 'Sedang', 'Intensif')),
  lifespan TEXT NOT NULL,
  description TEXT NOT NULL,
  image_url TEXT NOT NULL DEFAULT '',
  is_favorite BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Tabel Ulasan & Tips Komunitas Pemilik Kucing
CREATE TABLE IF NOT EXISTS public.breed_reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  breed_id UUID NOT NULL REFERENCES public.cat_breeds(id) ON DELETE CASCADE,
  author_name TEXT NOT NULL,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_breed_reviews_breed_id ON public.breed_reviews(breed_id);

-- 3. Berikan hak akses role anon & authenticated + aktifkan RLS untuk demo kuliah
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.cat_breeds TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.breed_reviews TO anon, authenticated;

ALTER TABLE public.cat_breeds ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.breed_reviews ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read cat_breeds" ON public.cat_breeds;
DROP POLICY IF EXISTS "Allow public insert cat_breeds" ON public.cat_breeds;
DROP POLICY IF EXISTS "Allow public update cat_breeds" ON public.cat_breeds;
DROP POLICY IF EXISTS "Allow public delete cat_breeds" ON public.cat_breeds;

CREATE POLICY "Allow public read cat_breeds" ON public.cat_breeds FOR SELECT USING (true);
CREATE POLICY "Allow public insert cat_breeds" ON public.cat_breeds FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update cat_breeds" ON public.cat_breeds FOR UPDATE USING (true) WITH CHECK (true);
CREATE POLICY "Allow public delete cat_breeds" ON public.cat_breeds FOR DELETE USING (true);

DROP POLICY IF EXISTS "Allow public read breed_reviews" ON public.breed_reviews;
DROP POLICY IF EXISTS "Allow public insert breed_reviews" ON public.breed_reviews;
DROP POLICY IF EXISTS "Allow public delete breed_reviews" ON public.breed_reviews;

CREATE POLICY "Allow public read breed_reviews" ON public.breed_reviews FOR SELECT USING (true);
CREATE POLICY "Allow public insert breed_reviews" ON public.breed_reviews FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public delete breed_reviews" ON public.breed_reviews FOR DELETE USING (true);

-- 4. Seed Data Awal (8 Ras Kucing Populer)
INSERT INTO public.cat_breeds (name, origin, temperament, care_level, lifespan, description, image_url, is_favorite)
VALUES
  (
    'British Shorthair',
    'Inggris',
    'Tenang, Mandiri, Ramah, Setia',
    'Mudah',
    '12–17 tahun',
    'Kucing berbulu pendek dan padat dengan pipi bulat menggemaskan. Sangat cocok untuk penghuni apartemen karena sifatnya yang santai, tidak terlalu berisik, dan mudah beradaptasi.',
    'https://images.unsplash.com/photo-1573865526739-10659fec78a5?auto=format&fit=crop&w=800&q=80',
    true
  ),
  (
    'Persia (Persian)',
    'Iran (Persia)',
    'Lembut, Kalem, Manja, Penyayang',
    'Intensif',
    '12–16 tahun',
    'Salah satu ras kucing paling populer di Indonesia. Dikenal dengan bulu panjang mewah dan wajah datar. Membutuhkan penyisiran bulu harian serta pembersihan area mata secara rutin.',
    'https://images.unsplash.com/photo-1518791841217-8f162f1e1131?auto=format&fit=crop&w=800&q=80',
    true
  ),
  (
    'Maine Coon',
    'Amerika Serikat',
    'Cerdas, Ramah, Aktif, Suka Bermain',
    'Sedang',
    '12–15 tahun',
    'Dijuluki raksasa lembut (gentle giant) karena tubuhnya besar dan berotot namun berhati sangat penyayang. Bulunya semi-panjang tahan air dan relatif mudah disisir 2–3 kali seminggu.',
    'https://images.unsplash.com/photo-1533738363-b7f9aef128ce?auto=format&fit=crop&w=800&q=80',
    false
  ),
  (
    'Scottish Fold',
    'Skotlandia',
    'Manis, Tenang, Akrab dengan Keluarga',
    'Sedang',
    '11–14 tahun',
    'Memiliki ciri khas telinga terlipat ke depan dan mata bulat besar seperti burung hantu. Sangat senang menemani pemiliknya bersantai dan membutuhkan pemeriksaan rutin kesehatan sendi.',
    'https://images.unsplash.com/photo-1592194996308-7b43878e84a6?auto=format&fit=crop&w=800&q=80',
    false
  ),
  (
    'Siamese (Siam)',
    'Thailand',
    'Vokal, Cerdas, Enerjik, Sosial',
    'Mudah',
    '15–20 tahun',
    'Ras kucing elegan dengan pola warna point gelap di telinga, wajah, kaki, dan ekor serta mata biru tajam. Sangat komunikatif dan senang berinteraksi langsung dengan manusia.',
    'https://images.unsplash.com/photo-1513245543132-31f507417b26?auto=format&fit=crop&w=800&q=80',
    false
  ),
  (
    'Ragdoll',
    'Amerika Serikat',
    'Sangat Jinak, Kalem, Penyayang',
    'Sedang',
    '13–18 tahun',
    'Dikenal suka melemas seperti boneka saat digendong. Memiliki mata biru cerah dan bulu halus seperti sutra yang jarang kusut meski tetap disarankan disisir beberapa kali seminggu.',
    'https://images.unsplash.com/photo-1543852786-1cf6624b9987?auto=format&fit=crop&w=800&q=80',
    false
  ),
  (
    'Bengal',
    'Amerika Serikat',
    'Atletis, Penasaran, Lincah, Pintar',
    'Mudah',
    '12–16 tahun',
    'Memiliki corak bulu eksotis menyerupai macan tutul mini. Sangat aktif, suka memanjat, dan membutuhkan banyak stimulasi mainan interaktif agar tidak bosan di dalam rumah.',
    'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&fit=crop&w=800&q=80',
    false
  ),
  (
    'Domestik Nusantara',
    'Indonesia',
    'Tangguh, Lincah, Adaptif, Cerdas',
    'Mudah',
    '14–18 tahun',
    'Kucing domestik lokal dengan daya tahan tubuh kuat dan kecerdasan tinggi. Sangat mudah dirawat, tidak rewel terhadap makanan, dan menjadi sahabat setia jika dirawat dengan kasih sayang.',
    'https://images.unsplash.com/photo-1495360010541-f48722b34f7d?auto=format&fit=crop&w=800&q=80',
    true
  );

-- 5. Seed Ulasan Komunitas Awal
INSERT INTO public.breed_reviews (breed_id, author_name, rating, comment)
SELECT id, 'Falix Iqbal', 5, 'Kucingnya super kalem dan nggak rewel! Cocok banget nemenin ngoding malam-malam.'
FROM public.cat_breeds WHERE name = 'British Shorthair' LIMIT 1;

INSERT INTO public.breed_reviews (breed_id, author_name, rating, comment)
SELECT id, 'Nadia Putri', 4, 'Tips: rutin sikat bulunya seminggu 2x biar bulu rontoknya terkendali dan makin halus.'
FROM public.cat_breeds WHERE name = 'British Shorthair' LIMIT 1;

INSERT INTO public.breed_reviews (breed_id, author_name, rating, comment)
SELECT id, 'Rizky Pratama', 5, 'Bulunya mewah banget, wajib sedia sisir khusus dan rajin bersihin area mata setiap pagi.'
FROM public.cat_breeds WHERE name = 'Persia (Persian)' LIMIT 1;

INSERT INTO public.breed_reviews (breed_id, author_name, rating, comment)
SELECT id, 'Salsa Aulia', 5, 'Kucing kampung paling tangguh dan pinter! Setelah steril dan rutin vaksin, badannya langsung gemoy.'
FROM public.cat_breeds WHERE name = 'Domestik Nusantara' LIMIT 1;
