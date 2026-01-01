# =====================================================
# Modular Kurrikulum - FIXED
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
cat("║   MODULAR KURRİKULUM YARATMA                              ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

con <- connect_db()
if (is.null(con)) stop("❌ Baza qoşulmadı!")

# Standart
az_standard <- dbGetQuery(con, "
  SELECT st.standard_text
  FROM standards st
  JOIN countries c ON st.country_id = c.id
  WHERE c.code = 'AZ' AND st.is_ai_generated = TRUE
  ORDER BY st.created_at DESC LIMIT 1
")

if (nrow(az_standard) == 0) stop("❌ Standart tapılmadı!")

standard_text <- az_standard$standard_text[1]
cat("✅ Standart:", nchar(standard_text), "simvol\n\n")

# ============================================
# KOMPONENT 1
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("KOMPONENT 1/4: ÜMUMİ TƏSVİR\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

prompt_1 <- paste0(
'# KOMPONENT 1: ÜMUMİ TƏSVİR

1-ci sinif Riyaziyyat kurrikulumunun birinci komponentini yarat.

## STRUKTURU:

# KOMPONENT 1: KURRİKULUMUN ÜMUMİ TƏSVİRİ

## 1.1. Məqsəd və Vizyiya
- Fənnin əhəmiyyəti
- İl sonu gözləntiləri
- 21-ci əsr konteksti
- OECD 2030, UNESCO 4 Pillars

## 1.2. Əsas Məlumat
- Fənn: Riyaziyyat
- Sinif: 1-ci (6-7 yaş)
- Həftəlik: 4 saat
- İllik: 136 saat (34 həftə)

## 1.3. İllik Struktur (5 Vahid)

| Vahid | Mövzu | Həftə | Saat |
|-------|-------|-------|------|
| 1 | Saylar 0-10 | 1-8 | 32 |
| 2 | Toplama/Çıxma 0-10 | 9-16 | 32 |
| 3 | Ölçmə və Zaman | 17-24 | 32 |
| 4 | Həndəsi Fiqurlar | 25-32 | 32 |
| 5 | Təkrar və Dərinləşdirmə | 33-34 | 8 |

## 1.4. Kompetensiyalar

**21-ci əsr (4Cs):**
- Critical Thinking
- Communication
- Collaboration
- Creativity

**Riyaziyyat-spesifik**
**Digital Literacy**

5-7 KB olmalıdır. ƏTRAFSLI.

## AZƏRBAYCAN STANDARTI:

',
standard_text
)

comp1 <- call_claude_api(prompt_1,
  system_prompt = "Kurrikulum ekspertisin.",
  max_tokens = 8000, temperature = 0.7)

cat("✅ Komp 1:", nchar(comp1), "simvol\n\n")
Sys.sleep(2)

# ============================================
# KOMPONENT 2
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("KOMPONENT 2/4: MƏZMUN STANDARTLARI\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

prompt_2 <- '
# KOMPONENT 2: MƏZMUN STANDARTLARI

İkinci komponenti yarat - ətraflı məzmun.

## STRUKTURU:

# KOMPONENT 2: MƏZMUN STANDARTLARI

## 2.1. Big Ideas (3-4 əsas)

### Big Idea 1: Say Anlayışı
**Essential Questions:**
- Saylar nədir?
- Necə istifadə edirik?

**Konseptlər:**
- Kardinallıq
- Ordinallıq
- Say xətti

[3 Big Idea daha...]

## 2.2. Vahid Məzmunu

### VAHİD 1: Saylar 0-10

**Scope:**
[Əhatə dairəsi]

**Bilgi Matrisi:**

| Bilgi | Bloom | DOK | Göstərici |
|-------|-------|-----|-----------|
| Tanımaq | Remember | 1 | Adlandırır |
| Saymaq | Apply | 2 | Düzgün sayır |
| Müqayisə | Analyze | 3 | İzah edir |

**SMART Məqsədlər:**
1. Şagird 0-10 sayları 90%% tanıyacaq (2 həftə)
2. [daha...]

[Hər 5 vahid üçün]

8-10 KB. ƏTRAFSLI.
'

comp2 <- call_claude_api(prompt_2,
  system_prompt = "Məzmun standartları ekspertisin. Bloom və DOK tətbiq edirsən.",
  max_tokens = 10000, temperature = 0.7)

cat("✅ Komp 2:", nchar(comp2), "simvol\n\n")
Sys.sleep(2)

# ============================================
# KOMPONENT 3 - HİSSƏ A (Vahid 1-2)
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("KOMPONENT 3A/4: TƏDRİS (Pedaqoji + Vahid 1-2)\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

prompt_3a <- '
# KOMPONENT 3A: TƏDRİS METODOLOGİYASI (hissə 1)

## STRUKTURU:

# KOMPONENT 3: TƏDRİS METODOLOGİYASI

## 3.1. Pedaqoji Yanaşmalar

**Konstruktivist**
**5E Model** (Engage, Explore, Explain, Elaborate, Evaluate)
**UDL**
**Inquiry-Based**

## 3.2. VAHİD 1: Saylar 0-10 (DƏRS PLANLARI)

### Dərs 1.1: Saylarla Tanışlıq (45 dəq)

**Məqsəd:** 1-5 sayları tanımaq

**5E:**
- Engage (7d): "Barmaqlar" oyunu
- Explore (15d): Manipulativ sayma
- Explain (12d): Müəllim model, say kartları
- Elaborate (10d): İş vərəqi
- Evaluate (6d): Exit ticket

**Materiallar:** Kubiclər, kartlar, tablet
**AI:** Khan Academy Kids (5d)
**Diferensiasiya:**
  - Dəstək: 1-3 say
  - Standart: 1-5
  - İrəli: 1-10

**Ev tapşırığı:** Evdə 5 obyekt tap

[32 dərs Vahid 1 üçün - HƏR DƏRSİ BU FORMATDA]

## 3.3. VAHİD 2: Toplama/Çıxma (DƏRS PLANLARI)

[32 dərs bu formatda]

15-20 KB. ÇOX ƏTRAFSLI - HƏR DƏRS.
'

comp3a <- call_claude_api(prompt_3a,
  system_prompt = "Dərs planlaşdırma ekspertisin. 5E və UDL tətbiq edirsən.",
  max_tokens = 16000, temperature = 0.7)

cat("✅ Komp 3A:", nchar(comp3a), "simvol\n\n")
Sys.sleep(2)

# ============================================
# KOMPONENT 3 - HİSSƏ B (Vahid 3-5 + AI)
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("KOMPONENT 3B/4: TƏDRİS (Vahid 3-5 + AI)\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

prompt_3b <- '
# KOMPONENT 3B: TƏDRİS (hissə 2)

DAVAM - Vahid 3, 4, 5 və AI.

## 3.4. VAHİD 3: Ölçmə (32 dərs)
[Hər dərs ətraflı 5E formatda]

## 3.5. VAHİD 4: Həndəsə (32 dərs)
[Hər dərs ətraflı]

## 3.6. VAHİD 5: Təkrar (8 dərs)
[Dərs planları]

## 3.7. AI və Texnologiya

**Platformalar:**

| AI Alət | Məqsəd | Vahid | Tezlik |
|---------|--------|-------|--------|
| Khan Academy Kids | Number | 1,2 | Gündəlik |
| Prodigy | Practice | 1-4 | 2x həftə |
| Mathletics | Skills | 2,3 | Həftəlik |

**Konkret istifadə:**
[Hər alət üçün ətraflı]

15-20 KB. ƏTRAFSLI.
'

comp3b <- call_claude_api(prompt_3b,
  system_prompt = "Dərs planlaşdırma və AI inteqrasiyası ekspertisin.",
  max_tokens = 16000, temperature = 0.7)

cat("✅ Komp 3B:", nchar(comp3b), "simvol\n\n")
Sys.sleep(2)

# ============================================
# KOMPONENT 4
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("KOMPONENT 4/4: QİYMƏTLƏNDİRMƏ\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

prompt_4 <- '
# KOMPONENT 4: QİYMƏTLƏNDİRMƏ

## STRUKTURU:

# KOMPONENT 4: QİYMƏTLƏNDİRMƏ

## 4.1. Fəlsəfə
- Assessment FOR (formativ)
- Assessment OF (summativ)
- Assessment AS (metakognitiv)

## 4.2. Formativ

| Metod | Tezlik | Alət |
|-------|--------|------|
| Exit tickets | Hər dərs | 2-3 sual |
| Quizlər | Həftəlik | Google Forms |
| Müşahidə | Davamlı | Checklist |

## 4.3. Summativ

**Vahid 1:**
- Test 60%% (10 sual, L1-L2)
- Performance 40%% (Praktik)

**Rubrika:**

| Kriteriya | 1 | 2 | 3 | 4 |
|-----------|---|---|---|---|
| Sayma | Səhv | Əksər OK | Hamısı | +İzah |

[Hər 5 vahid üçün]

## 4.4. Performans Vəzifələri

**Vahid 1: "Sinfimizi Say"**
- Kontekst: Real sinif
- Tapşırıq: Obyektləri say, qruplaşdır
- Rubrika: 4x4 ətraflı

[Hər vahid üçün]

## 4.5. PISA/TIMSS

[Alignment matrix]

10-12 KB. ƏTRAFSLI.
'

comp4 <- call_claude_api(prompt_4,
  system_prompt = "Qiymətləndirmə ekspertisin. PISA/TIMSS standartları bilirsən.",
  max_tokens = 12000, temperature = 0.7)

cat("✅ Komp 4:", nchar(comp4), "simvol\n\n")

# ============================================
# BİRLƏŞDİR
# ============================================

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("BİRLƏŞDİRİLİR...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

final_curriculum <- paste0(
  "# AZƏRBAYCAN RESPUBLİKASI\n",
  "# 1-Cİ SİNİF RİYAZİYYAT TƏDRİS KURRİKULUMU\n\n",
  "**Tarix:** ", format(Sys.time(), "%Y-%m-%d"), "\n",
  "**Çərçivələr:** OECD 2030, UNESCO, P21, PISA, TIMSS, UDL, Bloom, DOK\n\n",
  "---\n\n",
  comp1, "\n\n---\n\n",
  comp2, "\n\n---\n\n",
  comp3a, "\n\n",
  comp3b, "\n\n---\n\n",
  comp4, "\n\n",
  "**SON**\n"
)

cat("✅ Ümumi:", nchar(final_curriculum), "simvol (~", 
    round(nchar(final_curriculum)/1024), "KB)\n\n")

# Saxla
output_dir <- path.expand("~/Desktop/Tam_laihe_SI/03_Kurrikulumlar")
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

filename <- sprintf("FULL_Kurrikulum_MATH1_%s.md", format(Sys.time(), "%Y%m%d_%H%M"))
filepath <- file.path(output_dir, filename)
writeLines(final_curriculum, filepath, useBytes = TRUE)

cat("💾", filename, "-", round(file.size(filepath)/1024, 1), "KB\n\n")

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
cat("║   ✅ TAM KURRİKULUM HAZIR                                 ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

cat("📊 Komponentlər:\n")
cat("  1:", round(nchar(comp1)/1024, 1), "KB\n")
cat("  2:", round(nchar(comp2)/1024, 1), "KB\n")
cat("  3A:", round(nchar(comp3a)/1024, 1), "KB\n")
cat("  3B:", round(nchar(comp3b)/1024, 1), "KB\n")
cat("  4:", round(nchar(comp4)/1024, 1), "KB\n")
cat("  CƏMİ:", round(nchar(final_curriculum)/1024, 1), "KB\n\n")
