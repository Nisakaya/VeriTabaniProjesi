# Otel Rezervasyon ve Konaklama Yönetim Sistemi

**Geliştirici:** Hayrunnisa Kaya 445886 , Nurullah Kanar 455080
**Veritabanı:** PostgreSQL 19  
**Backend & API:** Python, Flask, Flasgger (Swagger UI), `psycopg2`  

---

## Proje Yapısı

* **`database/01_tablolar_ve_indeksler.sql`:** 14 tablo, birincil/yabancı anahtar (PK/FK) ilişkileri ve indeks tanımları.
* **`database/02_ornek_veriler.sql`:** Test işlemleri için örnek başlangıç verileri.
* **`database/03_triggerlar.sql`:** Tarih çakışmasını engelleyen ve check-in / check-out sonrası oda durumunu güncelleyen tetikleyiciler.
* **`database/04_prosedurler.sql`:** Rezervasyon oluşturma, check-in ve check-out/ödeme işlemlerini yürüten saklı yordamlar.
* **`database/05_view_ve_roller.sql`:** Müsait odalar (`vw_musait_odalar`) ve aktif konaklamalar (`vw_aktif_konaklamalar`) görünümleri ile rol tanımları.
* **`db.py`:** PostgreSQL veritabanı bağlantı ayarları.
* **`app.py`:** Flask REST API uç noktaları ve Swagger dokümantasyonu.
* **`templates/index.html`:** API'yi kullanan basit web arayüzü.

### ER Diyagramı
![ER Diyagramı](er_diyagrami.png)

---

## API Uç Noktaları

* **`GET /api/odalar/musait`:** Müsait odaları listeler (`vw_musait_odalar`).
* **`GET /api/konaklamalar/aktif`:** Aktif konaklamaları listeler (`vw_aktif_konaklamalar`).
* **`POST /api/rezervasyon`:** Yeni rezervasyon oluşturur (`sp_rezervasyon_olustur`).
* **`POST /api/checkin`:** Check-in işlemini yapar (`sp_checkin_yap`).
* **`PUT /api/checkout/<konaklama_id>`:** Check-out ve ödeme işlemini tamamlar (`sp_checkout_ve_odeme`).
* **`DELETE /api/rezervasyon/<rezervasyon_id>`:** Rezervasyonu siler.

---

## Kurulum ve Çalıştırma

1. Sanal ortamı oluşturup aktif edin:
   ```bash
   python3 -m venv venv
   source venv/bin/activate
