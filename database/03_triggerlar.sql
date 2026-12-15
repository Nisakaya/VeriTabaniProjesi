DROP TRIGGER IF EXISTS trg_checkin_oda_dolu ON Konaklama;
DROP TRIGGER IF EXISTS trg_checkout_oda_temizlik ON Konaklama;
DROP TRIGGER IF EXISTS trg_rezervasyon_cakisma_kontrol ON Rezervasyon;

CREATE OR REPLACE FUNCTION fn_checkin_oda_dolu()
RETURNS TRIGGER AS $$
DECLARE
    v_oda_id INT;
BEGIN
    SELECT OdaID INTO v_oda_id FROM Rezervasyon WHERE RezervasyonID = NEW.RezervasyonID;
    UPDATE Oda SET Durum = 'dolu' WHERE OdaID = v_oda_id;
    INSERT INTO IslemLog (TabloAdi, IslemTipi, KayitID, Aciklama)
    VALUES ('Konaklama', 'INSERT', NEW.KonaklamaID, 'Check-in yapildi. OdaID: ' || v_oda_id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_checkin_oda_dolu
AFTER INSERT ON Konaklama
FOR EACH ROW EXECUTE FUNCTION fn_checkin_oda_dolu();

CREATE OR REPLACE FUNCTION fn_checkout_oda_temizlik()
RETURNS TRIGGER AS $$
DECLARE
    v_oda_id INT;
BEGIN
    IF OLD.GercekCikisZamani IS NULL AND NEW.GercekCikisZamani IS NOT NULL THEN
        SELECT OdaID INTO v_oda_id FROM Rezervasyon WHERE RezervasyonID = NEW.RezervasyonID;
        UPDATE Oda SET Durum = 'temizlikte' WHERE OdaID = v_oda_id;
        INSERT INTO IslemLog (TabloAdi, IslemTipi, KayitID, Aciklama)
        VALUES ('Konaklama', 'UPDATE', NEW.KonaklamaID, 'Check-out yapildi, oda temizlige alindi. OdaID: ' || v_oda_id);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_checkout_oda_temizlik
AFTER UPDATE OF GercekCikisZamani ON Konaklama
FOR EACH ROW EXECUTE FUNCTION fn_checkout_oda_temizlik();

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

CREATE TRIGGER trg_rezervasyon_cakisma_kontrol
BEFORE INSERT ON Rezervasyon
FOR EACH ROW EXECUTE FUNCTION fn_rezervasyon_cakisma_kontrol();
