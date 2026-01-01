# =====================================================
# Modular Kurrikulum Yaratma - Hissə-hissə
# Hər komponent ayrıca, sonra birləşdirilir
# =====================================================

suppressPackageStartupMessages({
  library(DBI)
  library(RPostgres)
  library(tidyverse)
  library(httr)
  library(jsonlite)
})

source("00_database_connection.R")
source("04_ai_functions.R")

cat("\n╔════════════════════════════════════════════════════════════╗\n")
cat("║   MODULAR KURRİKULUM YARATMA SİSTEMİ                      ║\n")
cat("║   Hər komponent ayrıca → Birləşdirilir                    ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

con <- connect_db()
if (is.null(con)) stop("❌ Baza qoşulmadı!")

# Azərbaycan standartını oxu
az_standard <- dbGetQuery(con, "
  SELECT st.standard_text
  FROM standards st
  JOIN countries c ON st.country_id = c.id
  WHERE c.code = 'AZ' AND st.is_ai_generated = TRUE
  ORDER BY st.created_at DESC LIMIT 1
")

if (nrow(az_standard) == 0) stop("❌ Standart tapılmadı!")

standard_text <- az_standard$standard_text[1]
cat("✅ Standart oxundu:", nchar(standard_text), "simvol\n\n")

# ============================================
# KOMPONENT 1: ÜMUMİ TƏSVİR
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("KOMPONENT 1/4: ÜMUMİ TƏSVİR yaradılır...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

prompt_1 <- sprintf('
# KOMPONENT 1: KURRİKULUMUN ÜMUMİ TƏSVİRİ

## Azərbaycan Standartı:
%s

## Tapşırıq:
1-ci sinif Riyaziyyat kurrikulumunun YALNIZ 1-ci komponentini yarat:

### Strukturu:

# KOMPONENT 1: KURRİKULUMUN ÜMUMİ TƏSVİRİ

## 1.1. Məqsəd və Vizyiya
- Fənnin əhəmiyyəti və real həyatla əlaqəsi
- İl sonu gözləntiləri
- 21-ci əsr kontekstində əhəmiyyət
- OECD 2030 və UNESCO 4 Pillars əsasında

## 1.2. Əsas Məlumat
- Fənn, Sinif, Yaş qrupu
- Həftəlik saat: 4
- İllik saat: 136 (34 həftə)
- Dərs uzunluğu: 45 dəqiqə

## 1.3. İllik Struktur (4-5 Vahid)

| Vahid | Mövzu | Həftə | Saat | Əsas Konseptlər | Big Idea |
|-------|-------|-------|------|-----------------|----------|
| 1 | Saylar 0-10 | 1-8 | 32 | Say, miqdar, ardıcıllıq | Say anlayışı |
| 2 | Toplama və Çıxma | 9-16 | 32 | Əməliyyatlar, bərabərlik | Riyazi əməliyyatlar |
| ... |

## 1.4. Əsas Kompetensiyalar

**21-ci Əsr Bacarıqları (P21):**
- Critical Thinking: [konkret nümunələr]
- Communication: [konkret nümunələr]
- Collaboration: [konkret nümunələr]
- Creativity: [konkret nümunələr]

**Riyaziyyat-Spesifik:**
- Number Sense
- Problem Solving
- Mathematical Reasoning
- Mathematical Communication

**Kənar-fənni:**
- Digital Literacy
- Information Literacy
- Self-Management

ƏTRAFSLI və ƏHATƏLI yaz. Bu komponent 5-7 KB olmalıdır.
', standard_text)

comp1 <- call_claude_api(prompt_1, 
  system_prompt = "Sən kurrikulum üzrə ekspertsen. Ətraflı və əhatəli yazırsan.",
  max_tokens = 8000, temperature = 0.7)

cat("✅ Komponent 1:", nchar(comp1), "simvol\n\n")
Sys.sleep(2)

# ============================================
# KOMPONENT 2: MƏZMUN STANDARTLARI
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("KOMPONENT 2/4: MƏZMUN STANDARTLARI yaradılır...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

prompt_2 <- sprintf('
# KOMPONENT 2: MƏZMUN STANDARTLARI

## Azərbaycan Standartı və Komponent 1:
[Əsas məlumat əvvəlki komponentdən məlumdur]

## Tapşırıq:
YALNIZ 2-ci komponenti yarat - Məzmun Standartları

### Strukturu:

# KOMPONENT 2: MƏZMUN STANDARTLARI

## 2.1. Big Ideas və Essential Questions

### Big Idea 1: Say Anlayışı (Number Sense)
**Essential Questions:**
- Saylar nədir və niyə lazımdır?
- Saylar arasında hansı əlaqələr var?
- Real həyatda sayları necə istifadə edirik?

**Əsas Konseptlər:**
- Kardinallıq (How many?)
- Ordinallıq (Which position?)
- Say xətti
- Müqayisə

[2-3 Big Idea daha...]

## 2.2. Vahid üzrə Məzmun Təfsilatı

### VAHİD 1: Saylar 0-10 (8 həftə, 32 saat)

**Scope (Əhatə):**
- Sayların tanınması və yazılması
- 0-10 arası sayma
- Say xətti konsepsiyası
- Müqayisə (çox/az, böyük/kiçik)

**Bilgi və Bacarıqlar Matrisi:**

| Bilgi/Bacarıq | Bloom | DOK | Performans Göstəricisi |
|---------------|-------|-----|------------------------|
| 0-10 sayları tanımaq | Remember | 1 | Göstərilən sayı adlandırır |
| Obyektləri saymaq | Apply | 2 | 10-a qədər obyekti düzgün sayır |
| Sayları müqayisə etmək | Analyze | 3 | İki qrupu müqayisə edib izah edir |
| Say nümunələri yaratmaq | Create | 3 | Verilmiş miqdarla öz nümunəsini qurur |

**Öyrənmə Məqsədləri (SMART):**
1. Şagird 0-10 arası bütün sayları 90% dəqiqliklə tanıyacaq və yazacaq (2 həftə)
   - Bloom: Remember/Understand
   - DOK: Level 1-2

2. Şagird 10-a qədər obyektləri düzgün sayıb, nəticəni rəqəm və söz ilə ifadə edəcək
   - Bloom: Apply
   - DOK: Level 2

[Hər vahid üçün ətraflı...]

### VAHİD 2: Toplama və Çıxma (8 həftə, 32 saat)
[Eyni formatda...]

ƏTRAFSLI yaz, 8-10 KB.
', standard_text)

comp2 <- call_claude_api(prompt_2,
  system_prompt = "Məzmun standartları ekspertisin. Bloom və DOK səviyyələrini dəqiq tətbiq edirsən.",
  max_tokens = 10000, temperature = 0.7)

cat("✅ Komponent 2:", nchar(comp2), "simvol\n\n")
Sys.sleep(2)

# ============================================
# KOMPONENT 3: TƏDRİS METODOLOGİYASI
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("KOMPONENT 3/4: TƏDRİS METODOLOGİYASI yaradılır...\n")
cat("Bu ən böyük komponent - 3 hissədə yaradılacaq\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

# 3A - Pedaqoji Çərçivə və Vahid 1-2
cat("  3A: Pedaqoji yanaşmalar və Vahid 1-2...\n")

prompt_3a <- '
# KOMPONENT 3A: TƏDRİS METODOLOGİYASI (1-ci hissə)

## Tapşırıq:
Tədris metodologiyasının ilk hissəsini yarat:

# KOMPONENT 3: FƏNNİN TƏDRİSİ METODOLOGİYASI

## 3.1. Pedaqoji Çərçivə və Yanaşmalar

**Konstruktivist Öyrənmə:**
- Şagird aktiv bilgi qurur
- Əməli fəaliyyət əsaslı
- Sosial qarşılıqlı əlaqə
- [Konkret tətbiq nümunələri]

**5E İnstructional Model:**
- Engage: Maraq və motivasiya
- Explore: Tədqiqat və kəşf
- Explain: İzah və anlama
- Elaborate: Genişləndirmə
- Evaluate: Qiymətləndirmə

**Universal Design for Learning (UDL):**
- Multiple Means of Representation
- Multiple Means of Action
- Multiple Means of Engagement

**Inquiry-Based Learning**
**Collaborative Learning**
**Differentiated Instruction**

## 3.2. VAHİD 1: Saylar 0-10 (Dərs Planları)

**Vahid Məlumatı:**
- Müddət: 8 həftə (32 saat = 32 dərs)
- Məqsədlər: [əsas məqsədlər]

### Dərs 1.1: Saylarla Tanışlıq (45 dəq)

**SMART Məqsəd:** Şagirdlər 1-5 saylarını tanıyacaq və real obyektlərlə əlaqələndirəcək

**5E Model:**

**Engage (7 dəq):**
- Fəaliyyət: "Neçə barmaq?" oyunu
- Materiallar: Əllər
- Məqsəd: Sayların real həyatda istifadəsi

**Explore (15 dəq):**
- Fəaliyyət: Manipulativlərlə sərbəst sayma
- Materiallar: Rəngli kubiclər, düymələr, daşlar
- Qrup işi: 2-3 nəfərlik qruplar
- AI: Interaktiv say oyunu (tablet)

**Explain (12 dəq):**
- Müəllim modelləşdirmə: Say kartları
- Şagird izahı: "Neçə gördün?"
- Vizual: Say xətti (1-5)

**Elaborate (10 dəq):**
- İş vərəqi: Obyektləri say və dairə çək
- Real obyektlər: Sinif əşyaları
- Diferensiasiya:
  * Dəstək: 1-3 say, əlavə vizual
  * Standart: 1-5 say
  * İrəli: 1-10 say, nümunələr yarat

**Evaluate (6 dəq):**
- Exit Ticket: Şəkildəki 3 obyekti say
- Müşahidə: Sayma prosesi
- Sual: "Neçə görsən, necə bildin?"

**Materiallar:**
- Say kartları (1-5)
- Manipulativlər (min. 50 ədəd)
- İş vərəqi
- Tablet (AI oyun)
- Exit ticket kartları

**AI Tətbiqi:**
- Khan Academy Kids: Number recognition
- Müddət: 5 dəq
- Fərdi sürətlə

**Diferensiasiya (UDL):**
- ELL: Vizual say kartları, ana dili dəstəyi
- Special needs: Böyük manipulativlər, əlavə vaxt
- Gifted: 10-a qədər, nümunələr yarat

**Ev Tapşırığı:**
Evdə 5 obyekt tap və say (valideynlərə məktub)

[30-31 dərs daha bu formatda - HƏR DƏRS ƏTRAFSLI]

## 3.3. VAHİD 2: Toplama və Çıxma (Dərs Planları)

[16 dərs ətraflı...]

MAKSIMUM ƏTRAFSLI - bu komponent 15-20 KB olmalıdır.
'

comp3a <- call_claude_api(prompt_3a,
  system_prompt = "Dərs planlaşdırma ekspertisin. 5E modeli və UDL prinsiplərini peşəkar tətbiq edirsən.",
  max_tokens = 16000, temperature = 0.7)

cat("  ✅ 3A:", nchar(comp3a), "simvol\n\n")
Sys.sleep(2)

# 3B - Vahid 3-4 və AI
cat("  3B: Vahid 3-4 və AI tətbiqləri...\n")

prompt_3b <- '
# KOMPONENT 3B: TƏDRİS METODOLOGİYASI (2-ci hissə)

DAVAM et - Vahid 3 və 4:

## 3.4. VAHİD 3: Ölçmə (Dərs Planları)

[16 dərs ətraflı - eyni format]

## 3.5. VAHİD 4: Həndəsə (Dərs Planları)

[16 dərs ətraflı - eyni format]

## 3.6. Süni İntellekt və Texnologiya İnteqrasiyası

**AI Platformaları və Alətlər:**

| Platform | Məqsəd | Vahid | Tezlik | UDL | Qeyd |
|----------|--------|-------|--------|-----|------|
| Khan Academy Kids | Number sense | 1,2 | Gündəlik | Representation | Adaptive |
| Prodigy Math | Practice & review | 1-4 | 2x həftə | Engagement | Gamified |
| Mathletics | Skill building | 2,3 | Həftəlik | Action | Differentiated |
| SplashLearn | Interactive | 1-4 | Həftəlik | All | Multi-sensory |

**Konkret Tətbiq Nümunələri:**
[Hər platformun necə, nə vaxt, nə üçün istifadə edildiyi]

**AI Tutoring:**
- Virtual assistant
- Real-time feedback
- Personalized pathways

15-20 KB olmalıdır.
'

comp3b <- call_claude_api(prompt_3b,
  system_prompt = "AI və texnologiya inteqrasiyası ekspertisin.",
  max_tokens = 16000, temperature = 0.7)

cat("  ✅ 3B:", nchar(comp3b), "simvol\n\n")
Sys.sleep(2)

# ============================================
# KOMPONENT 4: QİYMƏTLƏNDİRMƏ
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("KOMPONENT 4/4: QİYMƏTLƏNDİRMƏ yaradılır...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

prompt_4 <- '
# KOMPONENT 4: QİYMƏTLƏNDİRMƏ

## Tapşırıq:
Əhatəli qiymətləndirmə komponenti yarat:

# KOMPONENT 4: QİYMƏTLƏNDİRMƏ

## 4.1. Qiymətləndirmə Fəlsəfəsi

**Assessment FOR Learning (Formativ)**
**Assessment OF Learning (Summativ)**
**Assessment AS Learning (Metakognitiv)**

PISA və TIMSS çərçivələri əsasında

## 4.2. Formativ Qiymətləndirmə (Davamlı)

[Ətraflı metodlar, alətlər, tezlik]

## 4.3. Summativ Qiymətləndirmə

**Vahid 1: Saylar 0-10**

Test (60%):
- Format: [ətraflı]
- Suallar: [nümunələr]
- Rubrika: [detailed]

Performance Task (40%):
- Tapşırıq: "Sinifimizi say"
- Rubrika: [4x4 ətraflı rubrika]
- DOK Level 3

[Hər 4 vahid üçün]

## 4.4. Performans Vəzifələri (Ətraflı)

[Hər vahid üçün 1-2 vəzifə + rubrikalar]

## 4.5. PISA/TIMSS Uyğunluq

[Detailed alignment matrix]

10-12 KB olmalıdır.
'

comp4 <- call_claude_api(prompt_4,
  system_prompt = "Qiymətləndirmə və assessment ekspertisin. PISA/TIMSS standartlarını tətbiq edirsən.",
  max_tokens = 12000, temperature = 0.7)

cat("✅ Komponent 4:", nchar(comp4), "simvol\n\n")

# ============================================
# BİRLƏŞDİRMƏ
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("BİRLƏŞDİRİLİR...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

final_curriculum <- paste0(
  "# AZƏRBAYCAN RESPUBLİKASI\n",
  "# 1-Cİ SİNİF RİYAZİYYAT TƏDRİS KURRİKULUMU\n",
  "## 4 Əsas Komponent Strukturu\n\n",
  "**Hazırlanma Tarixi:** ", format(Sys.time(), "%Y-%m-%d"), "\n",
  "**Beynəlxalq Çərçivələr:** OECD 2030, UNESCO, P21, PISA, TIMSS, UDL\n\n",
  "---\n\n",
  comp1, "\n\n---\n\n",
  comp2, "\n\n---\n\n",
  comp3a, "\n\n",
  comp3b, "\n\n---\n\n",
  comp4, "\n\n",
  "---\n\n",
  "**SON**\n"
)

cat("Ümumi uzunluq:", nchar(final_curriculum), "simvol (~", 
    round(nchar(final_curriculum)/1024), "KB)\n\n")

# Saxla
output_dir <- path.expand("~/Desktop/Tam_laihe_SI/03_Kurrikulumlar")
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

filename <- sprintf("FULL_Kurrikulum_MATH1_%s.md", format(Sys.time(), "%Y%m%d_%H%M"))
filepath <- file.path(output_dir, filename)
writeLines(final_curriculum, filepath, useBytes = TRUE)

cat("💾 Fayl:", filename, "\n")
cat("📏 Ölçü:", round(file.size(filepath)/1024, 1), "KB\n\n")

# Baza
country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = 'MATH'")$id[1]
grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = 1")$id[1]

dbGetQuery(con, "
  INSERT INTO curricula (country_id, subject_id, grade_id, curriculum_text,
                        document_source, is_ai_generated, generation_model)
  VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-4-modular')
  ON CONFLICT (country_id, subject_id, grade_id) 
  DO UPDATE SET curriculum_text = EXCLUDED.curriculum_text, updated_at = CURRENT_TIMESTAMP
  RETURNING id
", params = list(country_id, subject_id, grade_id, final_curriculum, filename))

disconnect_db(con)

cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   ✅ TAM və ƏHATƏLI KURRİKULUM HAZIR                      ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

cat("📊 Komponentlər:\n")
cat("  1. Ümumi Təsvir:", round(nchar(comp1)/1024, 1), "KB\n")
cat("  2. Məzmun Standartları:", round(nchar(comp2)/1024, 1), "KB\n")
cat("  3. Tədris (A+B):", round((nchar(comp3a)+nchar(comp3b))/1024, 1), "KB\n")
cat("  4. Qiymətləndirmə:", round(nchar(comp4)/1024, 1), "KB\n")
cat("  CƏMI:", round(nchar(final_curriculum)/1024, 1), "KB\n\n")

cat("✅ Proses tamamlandı!\n\n")
