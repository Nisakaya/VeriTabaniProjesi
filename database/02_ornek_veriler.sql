CREATE OR REPLACE FUNCTION fn_rezervasyon_cakisma_kontrol()
RETURNS TRIGGER AS $$
DECLARE
    v_cakisma_sayisi INT;
BEGIN
    SELECT COUNT(*) INTO v_cakisma_sayisi
    FROM Rezervasyon
    WHERE OdaID = NEW.OdaID
      AND Durum IN ('beklemede', 'onayli')
      AND (NEW.GirisTarihi < CikisTarihi AND NEW.CikisTarihi > GirisTarihi);

    IF v_cakisma_sayisi > 0 THEN
        RAISE EXCEPTION 'Secilen oda (% numarali OdaID) bu tarih araliginda zaten rezerve edilmis!', NEW.OdaID;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE sp_rezervasyon_olustur(
    p_misafir_id INT,
    p_oda_id INT,
    p_giris_tarihi DATE,
    p_cikis_tarihi DATE,
    p_kisi_sayisi INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_cikis_tarihi <= p_giris_tarihi THEN
        RAISE EXCEPTION 'Cikis tarihi giris tarihinden sonra olmalidir!';
    END IF;

    INSERT INTO Rezervasyon (MisafirID, OdaID, GirisTarihi, CikisTarihi, KisiSayisi, Durum)
    VALUES (p_misafir_id, p_oda_id, p_giris_tarihi, p_cikis_tarihi, p_kisi_sayisi, 'onayli');
END;
$$;


TRUNCATE TABLE 
    IslemLog, TemizlikKaydi, Odeme, KonaklamaHizmeti, Konaklama, 
    Rezervasyon, EkHizmet, Personel, Misafir, Oda, OdaTipi 
RESTART IDENTITY CASCADE;


INSERT INTO OdaTipi (TipAdi, Kapasite, Aciklama, TemelFiyat) VALUES
('Tek Kisilik Standart', 1, 'Tek kisilik yatak, klima, Wi-Fi', 1200.00),
('Cift Kisilik Deluxe', 2, 'Cift kisilik yatak, deniz manzarali, balkonlu', 2200.00),
('Aile Suiti', 4, '2 yatak odali genis suit, jakuzili', 3800.00);

INSERT INTO Oda (OdaNumarasi, Kat, OdaTipiID, Durum) VALUES
('101', 1, 1, 'bos'),
('102', 1, 1, 'bos'),
('201', 2, 2, 'bos'),
('202', 2, 2, 'bos'),
('301', 3, 3, 'bos');

INSERT INTO Misafir (Ad, Soyad, KimlikNo, Telefon, Eposta, DogumTarihi) VALUES
('Ahmet', 'Yilmaz', '11111111111', '05551112233', 'ahmet@mail.com', '1995-04-12'),
('Zeynep', 'Kaya', '22222222222', '05554445566', 'zeynep@mail.com', '1998-09-23'),
('Mehmet', 'Demir', '33333333333', '05557778899', 'mehmet@mail.com', '1990-01-15');


INSERT INTO Personel (Ad, Soyad, Gorev, IseGirisTarihi) VALUES
('Ayse', 'Ozturk', 'resepsiyon', '2024-03-01'),
('Fatma', 'Celik', 'kat gorevlisi', '2024-05-10');


INSERT INTO EkHizmet (HizmetAdi, BirimFiyat) VALUES
('Acik Bufe Kahvalti', 350.00),
('Havaalani Transferi', 800.00),
('Spa & Masaj', 1200.00);


CALL sp_rezervasyon_olustur(1, 1, '2026-12-15', '2026-12-18', 1);