# =====================================================
# Kompakt və Effektiv Kurrikulum Yaratma
# 4 Komponent + Token-optimized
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
cat("║   4 KOMPONENT KURRİKULUM YARATMA                          ║\n")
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

cat("✅ Standart oxundu\n\n")

# QISA VƏ FOKUSLU PROMPT
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("PROMPT HAZIRLANIР...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

# Standartı qısalt (ilk 3000 simvol)
standard_text <- substr(az_standard$standard_text[1], 1, 3000)

claude_prompt <- sprintf('
# TAPŞİRIQ: 1-ci sinif Riyaziyyat Kurrikulumu (4 Komponent)

## AZƏRBAYCAN STANDARTI (qısaldılmış)

%s

[... tam standart əsas götürülür]

## 4 ƏSAS KOMPONENT

Dünya təcrübəsinə (Finlandiya, Sinqapur, Estoniya, Yaponiya) uyğun:

### 1. KURRİKULUMUN ÜMUMİ TƏSVİRİ
- Məqsəd, vizyiya, fənnin əhəmiyyəti
- Həftəlik/illik saatlar  
- 4-5 vahid strukturu
- 21-ci əsr bacarıqları (4Cs)

### 2. MƏZMUN STANDARTLARI
- Big Ideas (3-4 əsas konsept)
- Essential Questions
- Hər vahid üçün məzmun
- Bloom və DOK səviyyələri

### 3. TƏDRİS METODOLOGİYASI
- Pedaqoji yanaşmalar (Inquiry, Collaborative)
- HƏR VAHİD üçün:
  * Dərs-dərs planı (5E model)
  * AI alətləri (konkret)
  * Diferensiasiya (UDL)
- Texnologiya inteqrasiyası

### 4. QİYMƏTLƏNDİRMƏ
- Formativ (gündəlik)
- Summativ (vahid/il sonu)
- Performans vəzifələri + rubrikalar
- PISA/TIMSS uyğunluq

## BEYNƏLXALQ ÇƏRÇIVƏLƏR

**İstifadə et:**
- OECD 2030 (Student Agency, Transformative Competencies)
- UNESCO 4 Pillars (Know, Do, Be, Live Together)
- P21 4Cs (Critical Thinking, Communication, Collaboration, Creativity)
- PISA Framework (Formulation, Employment, Interpretation)
- UDL (Multiple Means)
- Bloom + Webb DOK

**AI Tətbiqləri:**
Khan Academy, Prodigy, Adaptive platforms, AI tutors

## FORMAT
```markdown
# 1-Cİ SİNİF RİYAZİYYAT KURRİKULUMU

# KOMPONENT 1: ÜMUMİ TƏSVİR

## Məqsəd və Vizyiya
[2-3 paraqraf]

## Əsas Məlumat
- Həftəlik: 4 saat
- İllik: 136 saat (34 həftə)

## İllik Struktur
| Vahid | Mövzu | Həftə | Saat |
|-------|-------|-------|------|
| 1 | Saylar 1-10 | 1-8 | 32 |
| 2 | Toplama/Çıxma | 9-16 | 32 |
| 3 | Ölçmə | 17-24 | 32 |
| 4 | Həndəsə | 25-32 | 32 |
| 5 | Təkrar | 33-34 | 8 |

# KOMPONENT 2: MƏZMUN STANDARTLARI

## Big Ideas
1. **Say anlayışı**: [izah]
2. **Əməliyyatlar**: [izah]
3. **Ölçmə**: [izah]

## Vahid 1: Saylar 1-10

**Məzmun:**
- [Detallar]

**Öyrənmə Məqsədləri:**
1. [SMART] - Bloom: Apply, DOK: 2
2. [SMART] - Bloom: Understand, DOK: 1

# KOMPONENT 3: TƏDRİS METODOLOGİYASI

## Vahid 1 Dərs Planları

### Dərs 1.1: Sayları Tanıyaq (1 saat)

**Məqsəd:** Şagirdlər 1-5 saylarını tanıyacaq və yazacaq

**5E Model:**
- Engage (7d): Say mahnısı, real obyektlər
- Explore (15d): Manipulativlərlə sayma
- Explain (12d): Say kartları, yazma
- Elaborate (10d): İş vərəqi praktika
- Evaluate (6d): Exit ticket - 3 obyekt say

**Materiallar:** Say kartları, manipulativlər, vərəqlər
**AI:** Khan Academy Kids - number recognition
**Diferensiasiya:** 
  - Dəstək: 1-3 say
  - Standart: 1-5
  - İrəli: 1-10

[10-12 dərs daha...]

## AI və Texnologiya
| Alət | İstifadə | Tezlik |
|------|----------|--------|
| Khan Academy | Adaptive | Həftəlik |
| Prodigy | Game | 2x həftə |

# KOMPONENT 4: QİYMƏTLƏNDİRMƏ

## Formativ
- Exit tickets: hər dərs
- Mini quiz: həftəlik
- Müşahidə: davamlı

## Summativ - Vahid 1
**Test** (60%): 10 sual, L1-L2
**Performance** (40%): Obyektləri say və qruplaşdır

### Rubrika
| Kriteriya | 1 | 2 | 3 | 4 |
|-----------|---|---|---|---|
| Sayma | Səhv | Əksər OK | Hamısı OK | +İzah |
| Qrup | Yox | Sadə | Məntiqi | Yaradıcı |

## PISA/TIMSS Uyğunluq
- PISA: Formulation ✓, Employment ✓
- TIMSS: Know 30%, Apply 40%, Reason 30%
```

## QEYD

- QISa və KONKRET yaz
- HƏR DƏRS ətraflı (5E)
- AI praktik tətbiq
- 4 komponent TAM
- 40-50 KB ölçü kifayətdir

İndi yarat!
', standard_text)

cat("Prompt uzunluğu:", nchar(claude_prompt), "simvol (~", round(nchar(claude_prompt)/4), "token)\n\n")

# Claude API
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("CLAUDE API...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

start_time <- Sys.time()

claude_result <- call_claude_api(
  prompt = claude_prompt,
  system_prompt = "Sən praktik təhsil kurrikulumları yaradan ekspertsen. 4 komponent strukturunda, qısa və konkret yazırsan.",
  max_tokens = 16000,
  temperature = 0.7
)

duration <- as.numeric(difftime(Sys.time(), start_time, units = "secs"))

if (is.null(claude_result)) stop("❌ Cavab yoxdur!")

cat("\n✅ Alındı:", nchar(claude_result), "simvol\n")
cat("⏱️  ", round(duration/60, 1), "dəq\n\n")

# Saxla
output_dir <- path.expand("~/Desktop/Tam_laihe_SI/03_Kurrikulumlar")
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

filename <- sprintf("Kurrikulum_4Komp_MATH1_%s.md", format(Sys.time(), "%Y%m%d_%H%M"))
filepath <- file.path(output_dir, filename)
writeLines(claude_result, filepath, useBytes = TRUE)

cat("💾", filename, "-", round(file.size(filepath)/1024, 1), "KB\n\n")

# Baza
country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = 'MATH'")$id[1]
grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = 1")$id[1]

dbGetQuery(con, "
  INSERT INTO curricula (country_id, subject_id, grade_id, curriculum_text,
                        document_source, is_ai_generated, generation_model)
  VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-4-components')
  ON CONFLICT (country_id, subject_id, grade_id) 
  DO UPDATE SET curriculum_text = EXCLUDED.curriculum_text, updated_at = CURRENT_TIMESTAMP
  RETURNING id
", params = list(country_id, subject_id, grade_id, claude_result, filename))

disconnect_db(con)

cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   ✅ 4 KOMPONENT KURRİKULUM HAZIR                         ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

