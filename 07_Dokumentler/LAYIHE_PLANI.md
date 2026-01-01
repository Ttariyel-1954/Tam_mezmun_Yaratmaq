# TAM LAYİHƏ - TƏHSİL STANDARTLARI SİSTEMİ

## 1. LAYİHƏNİN MƏQSƏDI
Azərbaycanın ümumi orta təhsili üçün 8 ölkənin (Azərbaycan + 7 aparıcı ölkə) 
standartlarından, kurrikulumlarından və dərsliklərindən istifadə edərək:
- Nümunəvi Standartlar yaratmaq
- Nümunəvi Kurrikulumlar hazırlamaq  
- Nümunəvi Dərsliklər tərtib etmək

## 2. ÖLKƏLƏR (8 ölkə)
1. Azərbaycan (AZ) - Milli standartlar
2. Finlandiya (FI) - Ümumi keyfiyyət
3. Sinqapur (SG) - STEM excellence
4. Estoniya (EE) - Rəqəmsal təhsil
5. Yaponiya (JP) - Disiplin və keyfiyyət
6. Kanada (CA) - İnklyuziv təhsil
7. Cənubi Koreya (KR) - STEM və innovasiya
8. Böyük Britaniya (GB) - Cambridge sistem

## 3. SİNİFLƏR
İbtidai: 1-4 siniflər (İlk mərhələdə)
Ümumi orta: 5-9 siniflər (Sonrakı mərhələdə)
Tam orta: 10-11 siniflər (Sonrakı mərhələdə)

## 4. FƏNLƏR (İlk mərhələdə Riyaziyyat)
- Riyaziyyat (1-4 siniflər)
- Sonra: Fizika, Kimya, Biologiya və s.

## 5. İŞ AXINI
### Addım 1: PostgreSQL Bazasını Yaratmaq
- Database: arti_education_full
- Cədvəllər: countries, subjects, grades, standards, curricula, textbooks

### Addım 2: Məlumatları Bazaya Yükləmək
- 8 ölkənin standartlarını
- 8 ölkənin kurrikulumlarını
- 8 ölkənin dərsliklərini

### Addım 3: LAYİHƏ 1 - Standart Yaratmaq
- Input: 7 ölkənin standartları
- Process: AI (Claude Sonnet 4.5) ilə analiz və sintez
- Output: Azərbaycan üçün nümunəvi standart

### Addım 4: LAYİHƏ 2 - Kurrikulum Yaratmaq
- Input: Yaradılmış standart + 7 ölkənin kurrikulumları
- Process: AI ilə kurrikulum hazırlama
- Output: Azərbaycan üçün nümunəvi kurrikulum

### Addım 5: LAYİHƏ 3 - Dərslik Yaratmaq
- Input: Yaradılmış standart + kurrikulum + 7 ölkənin dərslikləri
- Process: AI ilə dərslik hazırlama
- Output: Azərbaycan üçün nümunəvi dərslik

## 6. TEXNOLOGIYA
- Database: PostgreSQL
- Backend: R (Shiny)
- AI: Claude Sonnet 4.5, GPT-4o
- Format: Markdown, HTML, PDF
