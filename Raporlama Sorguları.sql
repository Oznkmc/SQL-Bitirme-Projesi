use e_ticaret;


-- TABLOLARI TEMİZLEME
TRUNCATE TABLE Siparis_Detay;
TRUNCATE TABLE Siparis;
TRUNCATE TABLE Urun;
TRUNCATE TABLE Kategori;
TRUNCATE TABLE Musteri;
TRUNCATE TABLE Satici;

-- 1. En Çok Sipariş Veren 5 Müşteri
SELECT m.id, m.ad, m.soyad, COUNT(s.id) AS siparis_sayisi
FROM Musteri m
JOIN Siparis s ON m.id = s.musteri_id
GROUP BY m.id, m.ad, m.soyad
ORDER BY siparis_sayisi DESC
LIMIT 5;

-- 2. En Çok Satılan Ürünler
SELECT u.id, u.ad AS urun_adi, SUM(sd.adet) AS toplam_satis
FROM Urun u
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY u.id, u.ad
ORDER BY toplam_satis DESC;

-- 3. En Yüksek Ciroya Sahip Satıcılar
SELECT sa.id, sa.ad AS satici_adi, SUM(sd.adet * sd.fiyat) AS toplam_ciro
FROM Satici sa
JOIN Urun u ON sa.id = u.satici_id
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY sa.id, sa.ad
ORDER BY toplam_ciro DESC;

-- 4. Şehirlere Göre Müşteri Sayısı
SELECT sehir, COUNT(id) AS musteri_sayisi
FROM Musteri
GROUP BY sehir
ORDER BY musteri_sayisi DESC;

-- 5. Kategori Bazlı Toplam Satışlar
SELECT k.ad AS kategori_adi, SUM(sd.adet * sd.fiyat) AS toplam_satis
FROM Kategori k
JOIN Urun u ON k.id = u.kategori_id
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY k.id, k.ad
ORDER BY toplam_satis DESC;

-- 6. Siparişlerde Müşteri + Ürün + Satıcı Bilgisi
SELECT m.ad AS musteri_adi, u.ad AS urun_adi, sa.ad AS satici_adi
FROM Musteri m
JOIN Siparis s ON m.id = s.musteri_id
JOIN Siparis_Detay sd ON s.id = sd.siparis_id
JOIN Urun u ON sd.urun_id = u.id
JOIN Satici sa ON u.satici_id = sa.id;

-- 7. Hiç Satılmamış Ürünler
SELECT u.ad AS urun_adi
FROM Urun u
LEFT JOIN Siparis_Detay sd ON u.id = sd.urun_id
WHERE sd.urun_id IS NULL;

-- 8. Hiç Sipariş Vermemiş Müşteriler
SELECT m.ad AS musteri_adi
FROM Musteri m
LEFT JOIN Siparis s ON m.id = s.musteri_id
WHERE s.id IS NULL;

-- 9. Ortalama Sipariş Tutarını Geçen Siparişler (HAVING kullanımıyla)
SELECT s.id AS siparis_id, SUM(sd.adet * sd.fiyat) AS toplam_tutar
FROM Siparis s
JOIN Siparis_Detay sd ON s.id = sd.siparis_id
GROUP BY s.id
HAVING SUM(sd.adet * sd.fiyat) >
(SELECT AVG(sub.toplam) FROM (
            SELECT SUM(adet * fiyat) AS toplam
            FROM Siparis_Detay
            GROUP BY siparis_id) AS sub);

-- 10. En Çok Kazanç Sağlayan İlk 3 Kategori (HAVING ile)
SELECT k.ad AS kategori_adi, SUM(sd.adet * sd.fiyat) AS toplam_kazanc
FROM Kategori k
JOIN Urun u ON k.id = u.kategori_id
JOIN Siparis_Detay sd ON u.id = sd.urun_id
GROUP BY k.id, k.ad
HAVING SUM(sd.adet * sd.fiyat) > 0
ORDER BY toplam_kazanc DESC
LIMIT 3;

-- 11. En Az Bir Kez Elektronik Ürün Satın Alan Müşteriler (HAVING ile)
SELECT m.ad AS musteri_adi
FROM Musteri m
JOIN Siparis s ON m.id = s.musteri_id
JOIN Siparis_Detay sd ON s.id = sd.siparis_id
JOIN Urun u ON sd.urun_id = u.id
JOIN Kategori k ON u.kategori_id = k.id
GROUP BY m.id, m.ad
HAVING SUM(CASE WHEN k.ad = 'Elektronik' THEN 1 ELSE 0 END) > 0;
