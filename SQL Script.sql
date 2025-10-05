-- VERİTABANI OLUŞTUR
CREATE DATABASE E_Ticaret;
USE E_Ticaret;

-- MÜŞTERİ TABLOSU
CREATE TABLE Musteri (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(50),
    soyad VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    sehir VARCHAR(50),
    kayit_tarihi DATE
);

-- KATEGORİ TABLOSU
CREATE TABLE Kategori (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(50)
);

-- SATICI TABLOSU
CREATE TABLE Satici (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(100),
    adres VARCHAR(150)
);

-- ÜRÜN TABLOSU
CREATE TABLE Urun (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ad VARCHAR(100),
    fiyat DECIMAL(10,2),
    stok INT,
    kategori_id INT,
    satici_id INT,
    FOREIGN KEY (kategori_id) REFERENCES Kategori(id),
    FOREIGN KEY (satici_id) REFERENCES Satici(id)
);

-- SİPARİŞ TABLOSU
CREATE TABLE Siparis (
    id INT AUTO_INCREMENT PRIMARY KEY,
    musteri_id INT,
    tarih DATE,
    toplam_tutar DECIMAL(10,2),
    odeme_turu VARCHAR(20),
    FOREIGN KEY (musteri_id) REFERENCES Musteri(id)
);

-- SİPARİŞ DETAY TABLOSU
CREATE TABLE Siparis_Detay (
    id INT AUTO_INCREMENT PRIMARY KEY,
    siparis_id INT,
    urun_id INT,
    adet INT,
    fiyat DECIMAL(10,2),
    FOREIGN KEY (siparis_id) REFERENCES Siparis(id),
    FOREIGN KEY (urun_id) REFERENCES Urun(id)
);
-- Veri ekliyoruz

-- MÜŞTERİLER
INSERT INTO Musteri (ad, soyad, email, sehir, kayit_tarihi) VALUES
('Ali', 'Yılmaz', 'ali@example.com', 'İstanbul', '2024-01-10'),
('Ayşe', 'Demir', 'ayse@example.com', 'Ankara', '2024-02-15'),
('Mehmet', 'Kara', 'mehmet@example.com', 'İzmir', '2024-03-05'),
('Zeynep', 'Çelik', 'zeynep@example.com', 'Bursa', '2024-04-01'),
('Hasan', 'Kurt', 'hasan@example.com', 'Antalya', '2024-05-01');

-- KATEGORİLER
INSERT INTO Kategori (ad) VALUES 
('Elektronik'),
('Giyim'),
('Kitap');

-- SATICILAR
INSERT INTO Satici (ad, adres) VALUES 
('TechNova Ltd.', 'İstanbul'),
('Moda Trend', 'Ankara'),
('Kitap Dünyası', 'İzmir');

-- ÜRÜNLER
INSERT INTO Urun (ad, fiyat, stok, kategori_id, satici_id) VALUES
('Laptop', 15000, 10, 1, 1),
('Kulaklık', 500, 50, 1, 1),
('Tişört', 150, 100, 2, 2),
('Roman Kitabı', 80, 200, 3, 3),
('Tablet', 8000, 20, 1, 1);

-- SİPARİŞLER
INSERT INTO Siparis (musteri_id, tarih, toplam_tutar, odeme_turu) VALUES
(1, '2024-04-01', 15500, 'Kredi Kartı'),
(2, '2024-04-02', 150, 'Kapıda Ödeme'),
(3, '2024-04-05', 80, 'Kredi Kartı'),
(5, '2024-05-02', 16000, 'Kredi Kartı');

-- SİPARİŞ DETAYLARI
INSERT INTO Siparis_Detay (siparis_id, urun_id, adet, fiyat) VALUES
(1, 1, 1, 15000),
(1, 2, 1, 500),
(2, 3, 1, 150),
(3, 4, 1, 80),
(4, 1, 1, 15000),
(4, 5, 1, 8000);

-- SİPARİŞLER
INSERT INTO Siparis (musteri_id, tarih, toplam_tutar, odeme_turu) VALUES
(1, '2024-04-01', 15500, 'Kredi Kartı'),  
(1, '2024-04-05', 650, 'Kapıda Ödeme'),    
(2, '2024-04-02', 150, 'Kapıda Ödeme'),    
(3, '2024-04-05', 80, 'Kredi Kartı'),      
(1, '2024-04-10', 8000, 'Kredi Kartı'),     
(5, '2024-05-02', 16000, 'Kredi Kartı');    

-- SİPARİŞ DETAYLARI
INSERT INTO Siparis_Detay (siparis_id, urun_id, adet, fiyat) VALUES
(1, 1, 1, 15000),  
(1, 2, 1, 500),   
(2, 3, 2, 150),   
(3, 3, 1, 150),  
(4, 4, 1, 80),   
(5, 5, 1, 8000),  
(6, 1, 1, 15000), 
(6, 5, 1, 8000);  

-- Stok azaldığında güncelleme sorguları uygulama
DELIMITER $$

CREATE TRIGGER trg_stok_guncelle
AFTER INSERT ON Siparis_Detay
FOR EACH ROW
BEGIN
    UPDATE Urun
    SET stok = stok - NEW.adet
    WHERE id = NEW.urun_id;
END $$

DELIMITER ;
