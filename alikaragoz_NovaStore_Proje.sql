-- ============================================================
-- NovaStore E-Ticaret Veri Yönetim Sistemi
-- SQL Server (T-SQL) Proje Dosyası
-- ============================================================


-- ============================================================
-- BÖLÜM 1: Veri Tabanı Tasarımı (Logical Design ve DDL)
-- ============================================================

-- 1. Veri Tabanı Oluşturma
CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

-- 2. Tablo Gereksinimleri
-- Önce bağımsız (ana) tablolar oluşturulur: Categories ve Customers

-- A. Tablo: Categories (Kategoriler)
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName VARCHAR(50) NOT NULL
);
GO

-- C. Tablo: Customers (Müşteriler)
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    FullName VARCHAR(50),
    City VARCHAR(20),
    Email VARCHAR(100) UNIQUE
);
GO

-- Bağımlı tablolar oluşturulur: Products, Orders ve OrderDetails

-- B. Tablo: Products (Ürünler)
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2),
    Stock INT DEFAULT 0,
    CategoryID INT FOREIGN KEY REFERENCES Categories(CategoryID)
);
GO

-- D. Tablo: Orders (Siparişler)
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    CustomerID INT FOREIGN KEY REFERENCES Customers(CustomerID),
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2)
);
GO

-- E. Tablo: OrderDetails (Sipariş Detayları - Ara Tablo)
CREATE TABLE OrderDetails (
    DetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT FOREIGN KEY REFERENCES Orders(OrderID),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Quantity INT
);
GO


-- ============================================================
-- BÖLÜM 2: Veri Girişi (DML - Insert)
-- ============================================================

-- Görev 1: 5 adet Kategori ekleme
INSERT INTO Categories (CategoryName) VALUES
('Elektronik'),
('Giyim'),
('Kitap'),
('Kozmetik'),
('Ev ve Yaşam');
GO

-- Görev 2: Her kategoriye ait olacak şekilde toplam 14 Ürün ekleme
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES
('Kablosuz Kulaklık', 1250.00, 15, 1),
('Mekanik Klavye', 1850.00, 8, 1),
('Type-C Hızlı Şarj Adaptörü', 420.00, 45, 1),
('Taşınabilir SSD 1TB', 3100.00, 12, 1),
('Oversize Pamuklu Tişört', 380.00, 60, 2),
('Su Geçirmez Mevsimlik Mont', 2450.00, 9, 2),
('Slim Fit Kot Pantolon', 890.00, 25, 2),
('Veritabanı Yönetim Sistemleri', 320.00, 18, 3),
('Suç ve Ceza', 195.00, 40, 3),
('Algoritmalara Giriş', 410.00, 7, 3),
('Nemlendirici Yüz Kremi', 540.00, 30, 4),
('Güneş Koruyucu Losyon', 460.00, 14, 4),
('Çelik Termos 500ml', 650.00, 22, 5),
('Bambu Kesme Tahtası Seti', 290.00, 11, 5);
GO

-- Görev 3: 6 adet Müşteri kaydı oluşturma
INSERT INTO Customers (FullName, City, Email) VALUES
('Ahmet Yılmaz', 'İstanbul', 'ahmet.yilmaz@gmail.com'),
('Zeynep Kaya', 'Ankara', 'zeynep.kaya@hotmail.com'),
('Mehmet Demir', 'İzmir', 'mehmet.demir@outlook.com'),
('Elif Şahin', 'Bursa', 'elif.sahin@gmail.com'),
('Caner Öztürk', 'Antalya', 'caner.ozturk@yahoo.com'),
('Selin Aydın', 'Eskişehir', 'selin.aydin@gmail.com');
GO

-- Görev 4: Farklı tarihlerde yapılmış 10 Sipariş ekleme
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '2026-11-05 14:20:00', 1890.00),
(2, '2026-11-09 10:15:00', 2990.00),
(3, '2026-11-14 17:40:00', 3940.00),
(1, '2026-11-19 11:05:00', 2500.00),
(4, '2026-11-23 16:30:00', 1600.00),
(5, '2026-11-28 09:50:00', 800.00),
(2, '2026-12-01 19:10:00', 1780.00),
(6, '2026-12-04 13:25:00', 1120.00),
(3, '2026-12-08 15:45:00', 2880.00),
(4, '2026-12-11 20:05:00', 970.00);
GO

-- Görev 4 (Devam): Siparişlere ait Sipariş Detayları (OrderDetails) ekleme
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES
(1, 1, 1),
(1, 8, 2),
(2, 6, 1),
(2, 11, 1),
(3, 4, 1),
(3, 3, 2),
(4, 2, 1),
(4, 13, 1),
(5, 5, 3),
(5, 12, 1),
(6, 9, 2),
(6, 10, 1),
(7, 7, 2),
(8, 14, 2),
(8, 11, 1),
(9, 1, 2),
(9, 5, 1),
(10, 13, 1),
(10, 8, 1);
GO


-- ============================================================
-- BÖLÜM 3: Sorgulama ve Analiz (DQL - Select ve Joins)
-- ============================================================

-- 1. Temel Listeleme:
-- Stok miktarı 20'den az olan ürünlerin adını ve stok miktarını,
-- stok miktarına göre azalan sırada listeler.
SELECT
    ProductName AS [Ürün Adı],
    Stock AS [Stok Miktarı]
FROM Products
WHERE Stock < 20
ORDER BY Stock DESC;
GO

-- 2. Veri Birleştirme (JOIN):
-- Hangi müşterinin hangi tarihte sipariş verdiğini müşteri adı, şehir,
-- sipariş tarihi ve toplam tutar bilgileriyle listeler.
SELECT
    c.FullName AS [Müşteri Adı],
    c.City AS [Şehir],
    o.OrderDate AS [Sipariş Tarihi],
    o.TotalAmount AS [Toplam Tutar]
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
ORDER BY o.OrderDate DESC;
GO

-- 3. Çoklu Birleştirme ve Detay Raporu:
-- "Ahmet Yılmaz" isimli müşterinin aldığı ürünlerin isimlerini,
-- fiyatlarını ve kategorilerini listeler.
SELECT
    p.ProductName AS [Ürün Adı],
    p.Price AS [Fiyat],
    cat.CategoryName AS [Kategori]
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID
INNER JOIN Categories cat ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz';
GO

-- 4. Gruplama ve Aggregate Fonksiyonlar:
-- Hangi kategoride toplam kaç adet ürün bulunduğunu listeler.
SELECT
    cat.CategoryName AS [Kategori],
    COUNT(p.ProductID) AS [Ürün Sayısı]
FROM Categories cat
LEFT JOIN Products p ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryName
ORDER BY [Ürün Sayısı] DESC;
GO

-- 5. Ciro Analizi:
-- Her müşterinin şirkete kazandırdığı toplam ciroyu hesaplar,
-- en çok harcama yapandan en aza doğru sıralar.
SELECT
    c.FullName AS [Müşteri Adı],
    SUM(o.TotalAmount) AS [Toplam Ciro]
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FullName
ORDER BY [Toplam Ciro] DESC;
GO

-- 6. Zaman Analizi:
-- Bugünün tarihine göre siparişlerin üzerinden kaç gün geçtiğini hesaplar.
SELECT
    o.OrderID AS [Sipariş No],
    c.FullName AS [Müşteri Adı],
    o.OrderDate AS [Sipariş Tarihi],
    DATEDIFF(DAY, o.OrderDate, GETDATE()) AS [Geçen Gün Sayısı]
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
ORDER BY [Geçen Gün Sayısı] ASC;
GO


-- ============================================================
-- BÖLÜM 4: İleri Seviye Veri Tabanı Nesneleri
-- ============================================================

-- 1. View (Görünüm) Oluşturma:
-- Müşteri Adı, Sipariş Tarihi, Ürün Adı ve Adet bilgilerini
-- tek bir tablo gibi getiren vw_SiparisOzet görünümü.
CREATE VIEW vw_SiparisOzet AS
SELECT
    c.FullName AS [Müşteri Adı],
    o.OrderDate AS [Sipariş Tarihi],
    p.ProductName AS [Ürün Adı],
    od.Quantity AS [Adet]
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID;
GO

-- Oluşturulan View üzerinden örnek sorgu
SELECT * FROM vw_SiparisOzet
ORDER BY [Sipariş Tarihi] DESC;
GO

-- 2. Yedekleme (Backup):
-- NovaStoreDB veri tabanının C:\Yedek\ klasörüne tam yedeğini alır.
-- (Not: Komutu çalıştırmadan önce C:\Yedek\ klasörünün mevcut olması gerekir.)
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH FORMAT,
     NAME = 'NovaStoreDB Tam Yedek';
GO
