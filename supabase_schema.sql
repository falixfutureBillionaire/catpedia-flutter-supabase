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

CREATE TABLE IF NOT EXISTS public.breed_reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  breed_id UUID NOT NULL REFERENCES public.cat_breeds(id) ON DELETE CASCADE,
  author_name TEXT NOT NULL,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_breed_reviews_breed_id ON public.breed_reviews(breed_id);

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

INSERT INTO public.cat_breeds (name, origin, temperament, care_level, lifespan, description, image_url, is_favorite)
VALUES
  (
    'British Shorthair',
    'Inggris',
    'Tenang, Mandiri, Ramah',
    'Mudah',
    '12-17 tahun',
    'Berbulu pendek tebal dengan pipi bulat. Sifatnya santai, tidak terlalu berisik, dan cocok dipelihara di dalam rumah.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/british.jpg',
    true
  ),
  (
    'Persia',
    'Iran',
    'Kalem, Lembut, Manja',
    'Intensif',
    '12-16 tahun',
    'Kucing berbulu panjang lebat dengan wajah bulat. Perlu disisir setiap hari dan dibersihkan area matanya secara rutin.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/persian.jpg',
    true
  ),
  (
    'Maine Coon',
    'Amerika Serikat',
    'Cerdas, Ramah, Aktif',
    'Sedang',
    '12-15 tahun',
    'Bertubuh besar dengan bulu panjang dan ekor tebal, tapi karakternya sangat jinak dan mudah akrab dengan pemiliknya.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/mainecoon.jpg',
    false
  ),
  (
    'Scottish Fold',
    'Skotlandia',
    'Tenang, Manis, Akrab',
    'Sedang',
    '11-14 tahun',
    'Ciri khasnya ada di telinga yang terlipat ke depan dan mata bulat besar. Suka suasana rumah yang tenang.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/scottish.jpg',
    false
  ),
  (
    'Siamese',
    'Thailand',
    'Vokal, Aktif, Cerdas',
    'Mudah',
    '15-20 tahun',
    'Tubuhnya ramping dengan corak gelap di telinga, wajah, kaki, dan ekor. Sangat aktif dan suka diajak interaksi.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/siamese.jpg',
    false
  ),
  (
    'Ragdoll',
    'Amerika Serikat',
    'Jinak, Kalem, Penyayang',
    'Sedang',
    '13-18 tahun',
    'Bermata biru terang dengan bulu halus yang tidak mudah kusut. Dikenal sangat tenang saat digendong.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/ragdoll.jpg',
    false
  ),
  (
    'Bengal',
    'Amerika Serikat',
    'Lincah, Aktif, Penasaran',
    'Mudah',
    '12-16 tahun',
    'Corak bulunya menyerupai macan tutul. Suka memanjat, bermain, dan butuh ruang gerak atau mainan di rumah.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/bengal.jpg',
    false
  ),
  (
    'Domestik Nusantara',
    'Indonesia',
    'Tangguh, Lincah, Adaptif',
    'Mudah',
    '14-18 tahun',
    'Kucing domestik lokal dengan daya tahan tubuh kuat. Tidak rewel soal makanan dan mudah dirawat sehari-hari.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/domestic.jpg',
    true
  ),
  (
    'Sphynx',
    'Kanada',
    'Aktif, Ramah, Manja',
    'Intensif',
    '10-14 tahun',
    'Kucing tanpa bulu dengan kulit berkerut lembut. Butuh mandi rutin seminggu sekali untuk membersihkan minyak kulit dan tempat tidur yang hangat.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/sphynx.jpg',
    false
  ),
  (
    'Russian Blue',
    'Rusia',
    'Pemalu, Cerdas, Setia',
    'Mudah',
    '15-20 tahun',
    'Berbulu abu-abu perak yang pendek dan padat dengan mata hijau cerah. Cenderung tenang, bersih, dan sangat dekat dengan pemiliknya.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/russianblue.jpg',
    false
  ),
  (
    'Abyssinian',
    'Ethiopia',
    'Lincah, Penasaran, Cerdas',
    'Mudah',
    '12-15 tahun',
    'Salah satu ras kucing tertua dengan bulu pendek kecokelatan bercorak ticked. Sangat aktif memanjat dan tidak suka dibiarkan bosan.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/abyssinian.jpg',
    false
  ),
  (
    'Norwegian Forest',
    'Norwegia',
    'Tenang, Mandiri, Ramah',
    'Sedang',
    '14-16 tahun',
    'Kucing berbulu tebal tahan cuaca dingin dengan surai lebat di leher dan ekor panjang. Tumbuh besar namun pembawaannya sangat lembut.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/norwegian.jpg',
    false
  ),
  (
    'Turkish Angora',
    'Turki',
    'Cerdas, Aktif, Penyayang',
    'Sedang',
    '12-18 tahun',
    'Dikenal dengan bulu putih panjang sehalus sutra dan tubuh ramping. Senang bermain, cepat belajar, dan suka mencari perhatian.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/angora.jpg',
    false
  ),
  (
    'American Shorthair',
    'Amerika Serikat',
    'Santai, Ramah, Adaptif',
    'Mudah',
    '15-20 tahun',
    'Kucing berotot dengan corak tabby klasik yang tegas. Umurnya panjang, sehat, dan cocok untuk pemula maupun keluarga.',
    'https://raw.githubusercontent.com/falixfutureBillionaire/catpedia-flutter-supabase/main/assets/breeds/americanshorthair.jpg',
    false
  );

INSERT INTO public.breed_reviews (breed_id, author_name, rating, comment)
SELECT id, 'Falix Iqbal', 5, 'Karakternya tenang dan gampang dirawat, nggak terlalu berisik di rumah.'
FROM public.cat_breeds WHERE name = 'British Shorthair' LIMIT 1;

INSERT INTO public.breed_reviews (breed_id, author_name, rating, comment)
SELECT id, 'Nadia Putri', 4, 'Rutin disisir seminggu dua kali biar bulunya tetap halus dan nggak banyak rontok.'
FROM public.cat_breeds WHERE name = 'British Shorthair' LIMIT 1;

INSERT INTO public.breed_reviews (breed_id, author_name, rating, comment)
SELECT id, 'Rizky Pratama', 5, 'Bulunya tebal banget, wajib rajin sisir dan bersihin mata tiap pagi.'
FROM public.cat_breeds WHERE name = 'Persia' LIMIT 1;

INSERT INTO public.breed_reviews (breed_id, author_name, rating, comment)
SELECT id, 'Salsa Aulia', 5, 'Paling gampang dirawat dan daya tahan tubuhnya kuat.'
FROM public.cat_breeds WHERE name = 'Domestik Nusantara' LIMIT 1;
