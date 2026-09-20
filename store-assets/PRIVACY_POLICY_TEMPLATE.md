# Gizlilik Politikası — Moto-Diag: OBD Scanner

**Son güncelleme: Eylül 2026**

Bu Gizlilik Politikası, Ridebase ("biz", "bizim") tarafından geliştirilen **Moto-Diag: OBD Scanner** mobil uygulamasının ("Uygulama") kullanımıyla ilgili kişisel veri uygulamalarını açıklamaktadır.

---

## 1. Topladığımız Veriler

**Moto-Diag hiçbir kişisel veriyi sunucularımıza göndermez veya toplamaz.**

Uygulama, aşağıdaki verileri yalnızca cihazınızda yerel olarak işler:

| Veri Türü | Kullanım Amacı | Sunucuya Gönderilir mi? |
|---|---|---|
| Araç OBD-II verisi (RPM, hız, vb.) | Canlı gösterim ve rapor oluşturma | ❌ Hayır |
| DTC hata kodları | Tanılama ve AI analizi | ❌ Hayır |
| Bluetooth cihaz bilgisi | OBD adaptörüne bağlanma | ❌ Hayır |
| Uygulama tercihleri (tema, dil) | Uygulama ayarları | ❌ Hayır |

---

## 2. İzinler

Uygulama aşağıdaki cihaz izinlerine ihtiyaç duyar:

### Bluetooth
- **Neden:** ELM327 OBD-II adaptörüne bağlanmak için gereklidir.
- **Ne için kullanılmaz:** İzleme, reklam veya üçüncü taraf paylaşımı.

### Konum (Android)
- **Neden:** Android'de Bluetooth cihaz taraması için sistem tarafından zorunlu kılınmaktadır.
- **Hassas konum toplanmaz:** Konum verisi kaydedilmez veya iletilmez.

### Depolama / Dosyalar
- **Neden:** PDF rapor ve JSON verisi cihaza kaydetmek için gereklidir.
- **Yalnızca kullanıcının oluşturduğu dosyalar** için kullanılır.

---

## 3. Üçüncü Taraf Hizmetler

Uygulama herhangi bir üçüncü taraf analitik, reklam veya izleme SDK'sı içermemektedir.

Kullanılan kütüphaneler (tümü açık kaynak, ağ erişimi yok):
- Flutter framework
- syncfusion_flutter_gauges / charts (görselleştirme)
- tflite_flutter (cihaz üstü AI — internet bağlantısı gerektirmez)
- pdf / printing (rapor oluşturma)

---

## 4. Veri Güvenliği

Tüm veriler cihazınızda yerel olarak işlenir. Sunucularımız, bulut depolama veya veri tabanlarına hiçbir kullanıcı verisi gönderilmez.

---

## 5. Çocukların Gizliliği

Uygulama 4+ yaş derecelendirmesine sahiptir ancak çocuklara yönelik tasarlanmamıştır. 13 yaşın altındaki kullanıcılardan bilerek hiçbir veri toplanmaz.

---

## 6. Değişiklikler

Bu politikayı güncelleyebiliriz. Değişiklikler bu sayfada yayınlanır ve "Son güncelleme" tarihi güncellenir.

---

## 7. İletişim

Gizlilik politikasıyla ilgili sorularınız için:

**E-posta:** [E-POSTA ADRESİNİZİ BURAYA EKLEYIN]  
**Geliştirici:** Ridebase

---

> [!IMPORTANT]
> **Mücahit abi için not:** Bu dosyayı bir web sitesinde yayınlaman gerekiyor (GitHub Pages ücretsiz kullanılabilir).  
> Yayın URL'sini hem App Store Connect hem de Play Console'daki "Privacy Policy URL" alanına gir.
> E-posta adresini de doldur.

### Hızlı GitHub Pages Adımları:
1. GitHub'da yeni bir repo aç: `ridebase-privacy`
2. Bu dosyayı `index.md` olarak yükle
3. Settings → Pages → Source: main branch → Save
4. URL: `https://[kullanıcıadı].github.io/ridebase-privacy`
