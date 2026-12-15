from flask import Flask, request, jsonify, render_template
from flasgger import Swagger
from psycopg2.extras import RealDictCursor
from db import get_db_connection

app = Flask(__name__)
swagger = Swagger(app)

@app.route("/")
def home():
    return render_template("index.html")

@app.route("/api/odalar/musait", methods=["GET"])
def get_musait_odalar():
    """
    Müsait odaları listeler (vw_musait_odalar görünümünü kullanır)
    ---
    responses:
      200:
        description: Müsait odaların listesi
    """
    conn = get_db_connection()
    cur = conn.cursor(cursor_factory=RealDictCursor)
    cur.execute("SELECT * FROM vw_musait_odalar ORDER BY OdaNumarasi;")
    odalar = cur.fetchall()
    cur.close()
    conn.close()
    return jsonify(odalar), 200

@app.route("/api/konaklamalar/aktif", methods=["GET"])
def get_aktif_konaklamalar():
    """
    Aktif konaklayan misafirleri listeler
    ---
    responses:
      200:
        description: Aktif konaklamalar
    """
    conn = get_db_connection()
    cur = conn.cursor(cursor_factory=RealDictCursor)
    cur.execute("SELECT * FROM vw_aktif_konaklamalar;")
    liste = cur.fetchall()
    cur.close()
    conn.close()
    return jsonify(liste), 200

@app.route("/api/rezervasyon", methods=["POST"])
def create_rezervasyon():
    """
    Yeni rezervasyon oluşturur (sp_rezervasyon_olustur çağırır)
    ---
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          properties:
            misafir_id: {type: integer, example: 2}
            oda_id: {type: integer, example: 2}
            giris_tarihi: {type: string, example: "2026-12-20"}
            cikis_tarihi: {type: string, example: "2026-12-23"}
            kisi_sayisi: {type: integer, example: 2}
    responses:
      201:
        description: Rezervasyon başarıyla oluşturuldu
      400:
        description: Çakışma veya tarih hatası (Trigger tarafından engellendi)
    """
    data = request.get_json()
    conn = get_db_connection()
    cur = conn.cursor()
    try:
        cur.execute(
            "CALL sp_rezervasyon_olustur(%s, %s, %s, %s, %s);",
            (data["misafir_id"], data["oda_id"], data["giris_tarihi"], data["cikis_tarihi"], data["kisi_sayisi"])
        )
        conn.commit()
        return jsonify({"mesaj": "Rezervasyon basariyla olusturuldu!"}), 201
    except Exception as e:
        conn.rollback()
        return jsonify({"hata": str(e)}), 400
    finally:
        cur.close()
        conn.close()

@app.route("/api/checkin", methods=["POST"])
def checkin():
    """
    Rezervasyon için Check-in yapar (Odayı otomatik 'dolu' yapar)
    ---
    parameters:
      - name: body
        in: body
        required: true
        schema:
          type: object
          properties:
            rezervasyon_id: {type: integer, example: 1}
            personel_id: {type: integer, example: 1}
    responses:
      201:
        description: Check-in tamamlandı
    """
    data = request.get_json()
    conn = get_db_connection()
    cur = conn.cursor()
    try:
        cur.execute("CALL sp_checkin_yap(%s, %s);", (data["rezervasyon_id"], data["personel_id"]))
        conn.commit()
        return jsonify({"mesaj": "Check-in yapildi, oda durumu 'dolu' olarak guncellendi."}), 201
    except Exception as e:
        conn.rollback()
        return jsonify({"hata": str(e)}), 400
    finally:
        cur.close()
        conn.close()

@app.route("/api/checkout/<int:konaklama_id>", methods=["PUT"])
def checkout(konaklama_id):
    """
    Check-out yapar, faturayı hesaplar ve ödemeyi kaydeder
    ---
    parameters:
      - name: konaklama_id
        in: path
        type: integer
        required: true
      - name: body
        in: body
        required: true
        schema:
          type: object
          properties:
            odeme_turu: {type: string, example: "Kredi Kartı"}
    responses:
      200:
        description: Check-out ve ödeme tamamlandı
    """
    data = request.get_json()
    conn = get_db_connection()
    cur = conn.cursor()
    try:
        cur.execute("CALL sp_checkout_ve_odeme(%s, %s);", (konaklama_id, data["odeme_turu"]))
        conn.commit()
        return jsonify({"mesaj": "Check-out ve odeme tamamlandi, oda temizlige alindi."}), 200
    except Exception as e:
        conn.rollback()
        return jsonify({"hata": str(e)}), 400
    finally:
        cur.close()
        conn.close()

@app.route("/api/rezervasyon/<int:rezervasyon_id>", methods=["DELETE"])
def delete_rezervasyon(rezervasyon_id):
    """
    Rezervasyonu iptal eder (siler)
    ---
    parameters:
      - name: rezervasyon_id
        in: path
        type: integer
        required: true
    responses:
      200:
        description: Rezervasyon silindi
    """
    conn = get_db_connection()
    cur = conn.cursor()
    try:
        cur.execute("DELETE FROM Rezervasyon WHERE RezervasyonID = %s;", (rezervasyon_id,))
        conn.commit()
        return jsonify({"mesaj": f"Rezervasyon {rezervasyon_id} silindi."}), 200
    except Exception as e:
        conn.rollback()
        return jsonify({"hata": str(e)}), 400
    finally:
        cur.close()
        conn.close()

if __name__ == "__main__":
    app.run(debug=True, port=5000)
