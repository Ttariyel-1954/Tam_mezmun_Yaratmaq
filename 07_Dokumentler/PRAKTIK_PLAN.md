# PRAKTIK İŞ PLANI - 1-ci Sinif Riyaziyyat

## HAZIRKİ VƏZİYYƏT
- ✅ PostgreSQL bazası: arti_education_full
- ✅ 8 ölkə məlumatı
- ✅ 2 standart (AZ və FI - 1-ci sinif)
- ✅ 1 kurrikulum (AZ - 1-ci sinif)
- ❌ 7 ölkə üçün standartlar lazımdır

## STRATEGİYA - İKİ YOL

### YOL 1: Mövcud Layihəni İstifadə (TÖVSİYƏ EDİLİR)
Mövcud **Standart_bir_neçe_olke** layihəniz işləyir və nümunəvi standartlar yaradır.

**Addımlar:**
1. Standart_bir_neçe_olke layihəsini işə salırıq
2. 2 ölkə seçib 1-ci sinif Riyaziyyat standartı yaradırıq
3. Yaradılan nəticəni PostgreSQL bazasına import edirik
4. Prosesi təkrarlayırıq (müxtəlif ölkə cütləri)
5. Sonunda hamısını birləşdirib final standart alırıq

### YOL 2: Tam Avtomatlaşdırma (Daha Mürəkkəb)
Bütün prosesi bir skriptdə birləşdirmək.

## TÖVSİYƏ: YOL 1 ilə başlayaq

### KONKRET ADDIMLAR (İNDİ)

**ADDIM A: Standart_bir_neçe_olke layihəsini işə salaq**
```bash
cd ~/Desktop/Standart_bir_neçe_olke
./START_APP.sh
```

**ADDIM B: İnterfeysdə seçimlər:**
- Fənn: Riyaziyyat
- Sinif: 1
- Ölkə 1: Finlandiya (FI)
- Ölkə 2: Sinqapur (SG)
- → Nümunəvi standart yarat

**ADDIM C: Yaradılan faylı bazaya import et**
```bash
cd ~/Desktop/Tam_laihe_SI
Rscript 05_Scripts/01_import_standards.R
```

**ADDIM D: Prosesi təkrarla**
- FI + EE
- FI + JP
- SG + EE
- və s.

**ADDIM E: Bütün nəticələri sintez et**
- Final Azərbaycan standartı

## NÖVBƏTI MƏRHƏLƏLƏR

1. ✅ 1-ci sinif standartı tamamlandıqdan sonra
2. → Kurrikulum yaratmaq (Kurikulum_Duzelt layihəsi)
3. → Dərslik yaratmaq (Standart_books layihəsi)
4. → 2-ci, 3-cü, 4-cü siniflər

## SUAL
Hansı yolla getmək istəyirsiniz?
- A) Mövcud layihələri istifadə edib addım-addım (TÖVSİYƏ)
- B) Hamısını birləşdirən tam avtomatik sistem
