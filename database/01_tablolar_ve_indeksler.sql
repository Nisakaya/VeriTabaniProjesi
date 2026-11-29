CREATE TABLE OdaTipi (
    OdaTipiID SERIAL PRIMARY KEY,
    TipAdi VARCHAR(50) NOT NULL UNIQUE,
    Kapasite INT NOT NULL CHECK (Kapasite > 0),
    Aciklama VARCHAR(255) NULL,
    TemelFiyat NUMERIC(10, 2) NOT NULL CHECK (TemelFiyat >= 0)
);

CREATE TABLE Oda (
    OdaID SERIAL PRIMARY KEY,
    OdaNumarasi VARCHAR(10) NOT NULL UNIQUE,
    Kat INT NOT NULL,
    OdaTipiID INT NOT NULL,
    Durum VARCHAR(20) NOT NULL DEFAULT 'bos'
        CHECK (Durum IN ('bos', 'dolu', 'temizlikte', 'bakimda')),
    CONSTRAINT FK_Oda_OdaTipi FOREIGN KEY (OdaTipiID) REFERENCES OdaTipi(OdaTipiID)
);

CREATE TABLE SezonFiyati (
    SezonFiyatID SERIAL PRIMARY KEY,
    OdaTipiID INT NOT NULL,
    BaslangicTarihi DATE NOT NULL,
    BitisTarihi DATE NOT NULL,
    GecelikFiyat NUMERIC(10, 2) NOT NULL CHECK (GecelikFiyat >= 0),
    CONSTRAINT CK_Sezon_Tarih CHECK (BitisTarihi >= BaslangicTarihi),
    CONSTRAINT FK_SezonFiyati_OdaTipi FOREIGN KEY (OdaTipiID) REFERENCES OdaTipi(OdaTipiID)
);

CREATE TABLE Misafir (
    MisafirID SERIAL PRIMARY KEY,
    Ad VARCHAR(50) NOT NULL,
    Soyad VARCHAR(50) NOT NULL,
    KimlikNo VARCHAR(20) NOT NULL UNIQUE,
    Telefon VARCHAR(20) NOT NULL,
    Eposta VARCHAR(100) NOT NULL UNIQUE,
    DogumTarihi DATE NOT NULL
);

CREATE TABLE Personel (
    PersonelID SERIAL PRIMARY KEY,
    Ad VARCHAR(50) NOT NULL,
    Soyad VARCHAR(50) NOT NULL,
    Gorev VARCHAR(30) NOT NULL
        CHECK (Gorev IN ('resepsiyon', 'kat gorevlisi', 'yonetici')),
    IseGirisTarihi DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE Kullanici (
    KullaniciID SERIAL PRIMARY KEY,
    KullaniciAdi VARCHAR(50) NOT NULL UNIQUE,
    SifreHash VARCHAR(255) NOT NULL,
    Rol VARCHAR(20) NOT NULL
        CHECK (Rol IN ('misafir', 'resepsiyon', 'yonetici')),
    MisafirID INT NULL,
    PersonelID INT NULL,
    CONSTRAINT FK_Kullanici_Misafir FOREIGN KEY (MisafirID) REFERENCES Misafir(MisafirID),
    CONSTRAINT FK_Kullanici_Personel FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID),
    CONSTRAINT CK_Kullanici_Iliski CHECK (
        (MisafirID IS NOT NULL AND PersonelID IS NULL) OR 
        (MisafirID IS NULL AND PersonelID IS NOT NULL)
    )
);

CREATE TABLE Rezervasyon (
    RezervasyonID SERIAL PRIMARY KEY,
    MisafirID INT NOT NULL,
    OdaID INT NOT NULL,
    GirisTarihi DATE NOT NULL,
    CikisTarihi DATE NOT NULL,
    KisiSayisi INT NOT NULL CHECK (KisiSayisi > 0),
    Durum VARCHAR(20) NOT NULL DEFAULT 'beklemede'
        CHECK (Durum IN ('beklemede', 'onayli', 'iptal', 'tamamlandi')),
    OlusturmaTarihi TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT CK_Rezervasyon_Tarih CHECK (CikisTarihi > GirisTarihi),
    CONSTRAINT FK_Rezervasyon_Misafir FOREIGN KEY (MisafirID) REFERENCES Misafir(MisafirID),
    CONSTRAINT FK_Rezervasyon_Oda FOREIGN KEY (OdaID) REFERENCES Oda(OdaID)
);

CREATE TABLE Konaklama (
    KonaklamaID SERIAL PRIMARY KEY,
    RezervasyonID INT NOT NULL UNIQUE,
    GercekGirisZamani TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    GercekCikisZamani TIMESTAMP NULL,
    PersonelID INT NOT NULL,
    CONSTRAINT FK_Konaklama_Rezervasyon FOREIGN KEY (RezervasyonID) REFERENCES Rezervasyon(RezervasyonID),
    CONSTRAINT FK_Konaklama_Personel FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID)
);

CREATE TABLE EkHizmet (
    EkHizmetID SERIAL PRIMARY KEY,
    HizmetAdi VARCHAR(100) NOT NULL UNIQUE,
    BirimFiyat NUMERIC(10, 2) NOT NULL CHECK (BirimFiyat >= 0)
);

CREATE TABLE KonaklamaHizmeti (
    KonaklamaHizmetID SERIAL PRIMARY KEY,
    KonaklamaID INT NOT NULL,
    EkHizmetID INT NOT NULL,
    Adet INT NOT NULL DEFAULT 1 CHECK (Adet > 0),
    Tarih TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT FK_KonaklamaHizmeti_Konaklama FOREIGN KEY (KonaklamaID) REFERENCES Konaklama(KonaklamaID),
    CONSTRAINT FK_KonaklamaHizmeti_EkHizmet FOREIGN KEY (EkHizmetID) REFERENCES EkHizmet(EkHizmetID)
);

CREATE TABLE Odeme (
    OdemeID SERIAL PRIMARY KEY,
    KonaklamaID INT NOT NULL,
    Tutar NUMERIC(10, 2) NOT NULL CHECK (Tutar >= 0),
    OdemeTuru VARCHAR(20) NOT NULL CHECK (OdemeTuru IN ('nakit', 'kart')),
    Tarih TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT FK_Odeme_Konaklama FOREIGN KEY (KonaklamaID) REFERENCES Konaklama(KonaklamaID)
);

CREATE TABLE TemizlikKaydi (
    TemizlikID SERIAL PRIMARY KEY,
    OdaID INT NOT NULL,
    PersonelID INT NOT NULL,
    Tarih TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Durum VARCHAR(30) NOT NULL DEFAULT 'tamamlandi'
        CHECK (Durum IN ('planlandi', 'devam ediyor', 'tamamlandi')),
    CONSTRAINT FK_TemizlikKaydi_Oda FOREIGN KEY (OdaID) REFERENCES Oda(OdaID),
    CONSTRAINT FK_TemizlikKaydi_Personel FOREIGN KEY (PersonelID) REFERENCES Personel(PersonelID)
);

CREATE TABLE IslemLog (
    LogID SERIAL PRIMARY KEY,
    TabloAdi VARCHAR(50) NOT NULL,
    IslemTipi VARCHAR(20) NOT NULL,
    KayitID INT NOT NULL,
    Aciklama VARCHAR(500) NULL,
    IslemZamani TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IX_Rezervasyon_Oda_Tarih ON Rezervasyon (OdaID, GirisTarihi, CikisTarihi);
CREATE INDEX IX_Misafir_AdSoyad ON Misafir (Soyad, Ad);
