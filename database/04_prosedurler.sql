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

CREATE OR REPLACE PROCEDURE sp_checkin_yap(
    p_rezervasyon_id INT,
    p_personel_id INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Konaklama (RezervasyonID, GercekGirisZamani, PersonelID)
    VALUES (p_rezervasyon_id, CURRENT_TIMESTAMP, p_personel_id);
END;
$$;

CREATE OR REPLACE PROCEDURE sp_temizlik_baslat(
    p_oda_id INT,
    p_personel_id INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO TemizlikKaydi (OdaID, PersonelID, Tarih, Durum)
    VALUES (p_oda_id, p_personel_id, CURRENT_TIMESTAMP, 'devam ediyor');

    UPDATE Oda SET Durum = 'temizlikte' WHERE OdaID = p_oda_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_checkout_ve_odeme(
    p_konaklama_id INT,
    p_odeme_turu VARCHAR
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_rezervasyon_id INT;
    v_gun_sayisi INT;
    v_gunluk_fiyat NUMERIC(10, 2);
    v_ek_hizmet_toplam NUMERIC(10, 2);
    v_genel_toplam NUMERIC(10, 2);
BEGIN
    SELECT 
        r.RezervasyonID,
        GREATEST(1, (r.CikisTarihi - r.GirisTarihi)),
        ot.TemelFiyat
    INTO v_rezervasyon_id, v_gun_sayisi, v_gunluk_fiyat
    FROM Konaklama k
    INNER JOIN Rezervasyon r ON k.RezervasyonID = r.RezervasyonID
    INNER JOIN Oda o ON r.OdaID = o.OdaID
    INNER JOIN OdaTipi ot ON o.OdaTipiID = ot.OdaTipiID
    WHERE k.KonaklamaID = p_konaklama_id;

    SELECT COALESCE(SUM(kh.Adet * eh.BirimFiyat), 0)
    INTO v_ek_hizmet_toplam
    FROM KonaklamaHizmeti kh
    INNER JOIN EkHizmet eh ON kh.EkHizmetID = eh.EkHizmetID
    WHERE kh.KonaklamaID = p_konaklama_id;

    v_genel_toplam := (v_gun_sayisi * v_gunluk_fiyat) + v_ek_hizmet_toplam;

    INSERT INTO Odeme (KonaklamaID, Tutar, OdemeTuru, Tarih)
    VALUES (p_konaklama_id, v_genel_toplam, p_odeme_turu, CURRENT_TIMESTAMP);

    UPDATE Konaklama SET GercekCikisZamani = CURRENT_TIMESTAMP WHERE KonaklamaID = p_konaklama_id;
    UPDATE Rezervasyon SET Durum = 'tamamlandi' WHERE RezervasyonID = v_rezervasyon_id;
END;
$$;
