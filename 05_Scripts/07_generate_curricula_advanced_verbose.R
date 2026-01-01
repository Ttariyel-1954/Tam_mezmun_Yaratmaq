# =====================================================
# Qabaqcıl Multi-AI Kurrikulum Yaratma Sistemi
# VERBOSE Versiyası - Hər addım göstərilir
# =====================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   QABAQCIL KURRİKULUM YARATMA BAŞLAYIR                    ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

cat("⏱️  ", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n\n")

# ADDIM 1: Paketləri yüklə
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 1: R paketlərini yükləyirik...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("  📦 DBI paketi...\n")
suppressPackageStartupMessages(library(DBI))

cat("  📦 RPostgres paketi...\n")
suppressPackageStartupMessages(library(RPostgres))

cat("  📦 tidyverse paketi...\n")
suppressPackageStartupMessages(library(tidyverse))

cat("  📦 httr paketi...\n")
suppressPackageStartupMessages(library(httr))

cat("  📦 jsonlite paketi...\n")
suppressPackageStartupMessages(library(jsonlite))

cat("\n✅ Bütün paketlər yükləndi\n\n")

# ADDIM 2: Funksiyaları yüklə
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 2: Köməkçi funksiyaları yükləyirik...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("  📂 00_database_connection.R\n")
source("00_database_connection.R")

cat("  📂 04_ai_functions.R\n")
source("04_ai_functions.R")

cat("\n✅ Funksiyalar yükləndi\n\n")

# ADDIM 3: Bazaya qoşul
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 3: PostgreSQL bazasına qoşuluruq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

con <- connect_db()
if (is.null(con)) {
  cat("❌ XƏTA: Baza əlaqəsi qurulmadı!\n")
  quit(status = 1)
}

cat("\n")

# ADDIM 4: Fənn və sinif məlumatını al
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 4: Fənn və sinif məlumatını oxuyuruq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

subject_code <- "MATH"
grade_num <- 1

subject <- dbGetQuery(con, "SELECT name_az, name_en FROM subjects WHERE code = $1", 
                     params = list(subject_code))
grade <- dbGetQuery(con, "SELECT level_az, level_en FROM grades WHERE grade_number = $1", 
                   params = list(grade_num))

cat("  Fənn:", subject$name_az, "(", subject$name_en, ")\n")
cat("  Sinif:", grade$level_az, "(", grade$level_en, ")\n\n")

# ADDIM 5: Azərbaycan standartını oxu
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 5: YENİ YARADILMIŞ Azərbaycan standartını oxuyuruq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

az_standard <- dbGetQuery(con, "
  SELECT st.standard_text
  FROM standards st
  JOIN countries c ON st.country_id = c.id
  JOIN subjects s ON st.subject_id = s.id
  JOIN grades g ON st.grade_id = g.id
  WHERE c.code = 'AZ' AND s.code = $1 AND g.grade_number = $2
  AND st.is_ai_generated = TRUE
  ORDER BY st.created_at DESC
  LIMIT 1
", params = list(subject_code, grade_num))

if (nrow(az_standard) == 0) {
  cat("❌ XƏTA: Azərbaycan standartı tapılmadı!\n")
  cat("   Əvvəlcə standart yaratmalısınız.\n")
  disconnect_db(con)
  quit(status = 1)
}

cat("  ✅ Standart tapıldı\n")
cat("  📏 Uzunluq:", nchar(az_standard$standard_text[1]), "simvol\n\n")

# ADDIM 6: Referans kurrikulumları topla
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 6: 7 ölkənin kurrikulumlarını toplayırıq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

country_codes <- c("FI", "SG", "EE", "JP", "CA", "KR", "GB")
curricula_text <- ""
found_count <- 0

for (i in seq_along(country_codes)) {
  country_code <- country_codes[i]
  cat(sprintf("  [%d/%d] %s oxunur...", i, length(country_codes), country_code))
  
  cur <- dbGetQuery(con, "
    SELECT cr.curriculum_text, c.name_az, c.specialty
    FROM curricula cr
    JOIN countries c ON cr.country_id = c.id
    JOIN subjects s ON cr.subject_id = s.id
    JOIN grades g ON cr.grade_id = g.id
    WHERE c.code = $1 AND s.code = $2 AND g.grade_number = $3
  ", params = list(country_code, subject_code, grade_num))
  
  if (nrow(cur) > 0) {
    cat(" ✓", cur$name_az, "-", nchar(cur$curriculum_text), "simvol\n")
    
    curricula_text <- paste0(curricula_text, "\n\n")
    curricula_text <- paste0(curricula_text, "═══════════════════════════════════════════════════\n")
    curricula_text <- paste0(curricula_text, "## ", cur$name_az, "\n")
    curricula_text <- paste0(curricula_text, "**Xüsusiyyət:** ", cur$specialty, "\n")
    curricula_text <- paste0(curricula_text, "═══════════════════════════════════════════════════\n\n")
    
    # Uzun kurrikulumları qısalt
    if (nchar(cur$curriculum_text) > 4000) {
      curricula_text <- paste0(curricula_text, substr(cur$curriculum_text, 1, 4000), "\n[...qısaldılıb...]\n\n")
    } else {
      curricula_text <- paste0(curricula_text, cur$curriculum_text, "\n\n")
    }
    
    found_count <- found_count + 1
  } else {
    cat(" ✗ Tapılmadı\n")
  }
}

cat("\n  Cəmi:", found_count, "/", length(country_codes), "ölkə tapıldı\n")
cat("  ℹ️  Qeyd: Tapılmayan ölkələr istifadə edilməyəcək\n\n")

# ADDIM 7: Claude promptunu hazırla
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 7: Kurrikulum üçün AI promptunu hazırlayırıq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

claude_prompt <- sprintf("
# TAPŞİRIQ: ƏHATƏLI TƏDRİS KURRİKULUMU HAZIRLAMAQ

## KONTEKST

Azərbaycan üçün **%s fənni, %s** üçün:
- Yeni yaradılmış standart əsasında
- Beynəlxalq təcrübələrdən istifadə edərək
- 4 əsas komponenti tam əhatə edərək
- Dərslik yazılması üçün TAM HAZIR

PRAKTIK, TƏTBİQ EDİLƏ BİLƏN kurrikulum hazırla.

## 1. ƏSAS SƏNƏD: AZƏRBAYCAN STANDARTI

%s

## 2. REFERANS KURRİKULUMLAR

%s

## 3. DÖRD ƏSAS KOMPONENT

### KOMPONENT 1: MƏQSƏD VƏ MÜNDƏRİCAT
- Ümumi məqsədlər və vizyiya
- Məzmun standartları (Big Ideas)
- İllik məzmun xəritəsi
- Bilgi və bacarıq proqressiyası

### KOMPONENT 2: TƏDRİS VƏ ÖYRƏNMƏ
- Pedaqoji yanaşmalar
- VAHİDLƏR - dərs-dərs planı
- Texnologiya və AI inteqrasiyası
- Diferensiasiya

### KOMPONENT 3: QİYMƏTLƏNDİRMƏ
- Formativ qiymətləndirmə
- Summativ qiymətləndirmə
- Rubrikalar
- Performans vəzifələri

### KOMPONENT 4: DƏSTƏK VƏ İNKİŞAF
- Müəllim dəstəyi
- Şagird dəstəyi
- Ailə cəlb edilməsi
- İcma əlaqələri

## 4. KRİTİK TƏLƏBLƏR

- HƏR VAHİD üçün DETALLI dərs planı
- HƏR DƏRS üçün 5E Model (Engage, Explore, Explain, Elaborate, Evaluate)
- Süni İntellekt tətbiqləri GENİŞ əks etdirilməli
- Qiymətləndirmə RUBRİKALARI konkret olmalı
- Dərslik yazıçıları üçün AÇIQ təlimatlar
- PRAKTIK və REAL nümunələr

## FORMAT
```markdown
# AZƏRBAYCAN - %s KURRİKULUMU
## %s

---

# 1. ÜMUMİ MƏLUMAT

**Fənn:** %s
**Sinif:** %s
**Həftəlik saat:** [X] saat
**İllik saat:** [Y] saat (34 həftə)

---

# 2. KOMPONENT 1: MƏQSƏD VƏ MÜNDƏRİCAT

## 2.1. Ümumi Məqsədlər
[İl sonu gözləntiləri]

## 2.2. İllik Məzmun Xəritəsi

| Vahid | Ad | Həftə | Saat | Əsas Mövzular |
|-------|-----|-------|------|---------------|
| 1 | [Ad] | 1-4 | X | [Mövzular] |
| 2 | [Ad] | 5-8 | Y | [Mövzular] |
[...]

---

# 3. KOMPONENT 2: TƏDRİS VƏ ÖYRƏNMƏ

## 3.1. VAHİD 1: [AD]

**Müddət:** X həftə (Y saat)

### Dərs-dərs Planı

**DƏRS 1.1: [Mövzu]**

**Məqsəd:** [SMART məqsəd]

**5E Model:**
- **Engage** (10 dəq): [Konkret fəaliyyət]
- **Explore** (15 dəq): [Tədqiqat fəaliyyəti]
- **Explain** (15 dəq): [İzah və təqdimat]
- **Elaborate** (15 dəq): [Genişləndirmə]
- **Evaluate** (5 dəq): [Qiymətləndirmə]

**Materiallar:** [Siyahı]
**AI Alətləri:** [Konkret]
**Diferensiasiya:** [Strategiya]
**Ev Tapşırığı:** [Tapşırıq]

**DƏRS 1.2: [Mövzu]**
[Eyni format]

[HƏR vahid, HƏR dərs üçün təkrarla]

## 3.2. Süni İntellekt Tətbiqləri

| Alət | Məqsəd | Hansı Dərsdə | Necə İstifadə |
|------|--------|--------------|---------------|
| [AI Tool] | [Məqsəd] | Dərs X.Y | [Təsvir] |

---

# 4. KOMPONENT 3: QİYMƏTLƏNDİRMƏ

## 4.1. Formativ Qiymətləndirmə

| Metod | Tezlik | Alət |
|-------|--------|------|
| Exit Tickets | Hər dərs | [Şablon] |
| Quick Quiz | Həftəlik | [Nümunə] |

## 4.2. Summativ Qiymətləndirmə

| Vahid | Növ | Çəki | Rubrika |
|-------|-----|------|---------|
| 1 | Test | X%% | [Link] |

## 4.3. Rubrikalar

### Vahid 1 Rubrikası

| Kriteriya | Başlanğıc | İnkişaf | Səriştəli | Qabaqcıl |
|-----------|-----------|---------|-----------|----------|
| [Kriteriya] | [1] | [2] | [3] | [4] |

---

# 5. KOMPONENT 4: DƏSTƏK

## 5.1. Müəllim Dəstəyi
[Resurslar və təlimlər]

## 5.2. Şagird Dəstəyi
[Diferensiasiya strategiyaları]

## 5.3. Ailə Cəlb Edilməsi
[Kommunikasiya planı]

---

# ƏLAVƏLƏR

## A. Resurslar Kataloqu
[Tam siyahı]

## B. Nümunə Dərs Planları
[3-5 tam dərs planı]

## C. Qiymətləndirmə Bank
[Nümunə testlər və vəzifələr]
```

İndi ƏHATƏLI, DETALLI, İSTİFADƏYƏ HAZIR kurrikulum yarat!
",
subject$name_az, grade$level_az,
az_standard$standard_text[1],
curricula_text,
subject$name_az, grade$level_az,
subject$name_az, grade$level_az)

cat("  Prompt uzunluğu:", nchar(claude_prompt), "simvol\n\n")

# ADDIM 8: Claude API çağırışı
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 8: Claude Sonnet 4.5 ilə kurrikulum yaradılır...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("  ⏱️  Başlanğıc:", format(Sys.time(), "%H:%M:%S"), "\n")
cat("  🔄 Gözləyin, AI işləyir...\n")
cat("  💡 Bu 3-6 dəqiqə çəkə bilər (kurrikulum standartdan uzundur)\n\n")

start_time <- Sys.time()

claude_result <- call_claude_api(
  prompt = claude_prompt,
  system_prompt = "Sən Azərbaycan üçün təhsil kurrikulumları hazırlayan ekspert pedaqoqsan. Kurrikulumları praktik, tətbiq edilə bilən və müəllim üçün istifadəsi asan formatda hazırlayırsan.",
  max_tokens = 16000,
  temperature = 1.0
)

end_time <- Sys.time()
duration <- as.numeric(difftime(end_time, start_time, units = "secs"))

if (is.null(claude_result)) {
  cat("\n❌ XƏTA: Claude cavab vermədi!\n")
  disconnect_db(con)
  quit(status = 1)
}

cat("\n  ✅ Claude cavab verdi!\n")
cat("  ⏱️  Müddət:", round(duration, 1), "saniyə\n")
cat("  📏 Cavab uzunluğu:", nchar(claude_result), "simvol\n\n")

# ADDIM 9: GPT-4o təkmilləşdirmə (opsional)
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 9: GPT-4o ilə təkmilləşdirmə (opsional)...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

api_key_check <- get_openai_api_key()

if (api_key_check != "") {
  cat("  🔑 OpenAI API key tapıldı\n")
  cat("  🔄 GPT-4o çağırılır...\n\n")
  
  gpt_start <- Sys.time()
  
  gpt_prompt <- sprintf("
Azərbaycan üçün %s kurrikulumu hazırlanıb.

YALNIZ əsas təkmilləşdirmə təkliflərini ver:
1. Dərs planlarına konkret AI alətləri əlavə et
2. Qiymətləndirmə metodlarını daha praktik et
3. Müəllim üçün konkret məsləhətlər

Kurrikulum:
%s

Qısa cavab (max 2000 söz):
", subject$name_az, substr(claude_result, 1, 3000))
  
  gpt_result <- tryCatch({
    call_gpt_api(
      prompt = gpt_prompt,
      system_prompt = "Sən təhsil texnologiyaları və praktik pedaqogika üzrə ekspertsen.",
      max_tokens = 4000
    )
  }, error = function(e) {
    cat("  ⚠️  GPT xətası:", e$message, "\n")
    return(NULL)
  })
  
  gpt_end <- Sys.time()
  gpt_duration <- as.numeric(difftime(gpt_end, gpt_start, units = "secs"))
  
  if (!is.null(gpt_result)) {
    cat("  ✅ GPT-4o cavab verdi\n")
    cat("  ⏱️  Müddət:", round(gpt_duration, 1), "saniyə\n")
    cat("  📏 Əlavə uzunluq:", nchar(gpt_result), "simvol\n\n")
    
    final_result <- paste0(
      claude_result,
      "\n\n═══════════════════════════════════════════════════════════════\n",
      "# ƏLAVƏ TƏKMİLLƏŞDİRMƏLƏR (GPT-4o)\n",
      "═══════════════════════════════════════════════════════════════\n\n",
      gpt_result
    )
  } else {
    final_result <- claude_result
  }
} else {
  cat("  ℹ️  OpenAI API key yoxdur, yalnız Claude istifadə edilir\n\n")
  final_result <- claude_result
}

# ADDIM 10: Faylda saxla
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 10: Nəticəni faylda saxlayırıq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

output_dir <- "~/Desktop/Tam_laihe_SI/03_Kurrikulumlar"
output_dir <- path.expand(output_dir)
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
filename <- sprintf("Advanced_Kurrikulum_%s_%dsinif_%s.md", 
                   subject_code, grade_num, timestamp)
filepath <- file.path(output_dir, filename)

writeLines(final_result, filepath, useBytes = TRUE)

file_size <- file.size(filepath)
cat("  📁 Fayl:", filename, "\n")
cat("  📏 Ölçü:", round(file_size/1024, 1), "KB\n")
cat("  📝 Sətir sayı:", length(readLines(filepath)), "\n\n")

# ADDIM 11: Bazaya yaz
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 11: PostgreSQL bazasına yazırıq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                        params = list(subject_code))$id[1]
grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1", 
                      params = list(grade_num))$id[1]

cat("  📊 IDs: country=", country_id, ", subject=", subject_id, ", grade=", grade_id, "\n")

query <- "
  INSERT INTO curricula (country_id, subject_id, grade_id, curriculum_text,
                        document_source, is_ai_generated, generation_model)
  VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-sonnet-4-5 + gpt-4o')
  ON CONFLICT (country_id, subject_id, grade_id) 
  DO UPDATE SET 
    curriculum_text = EXCLUDED.curriculum_text,
    document_source = EXCLUDED.document_source,
    is_ai_generated = TRUE,
    generation_model = 'claude-sonnet-4-5 + gpt-4o',
    updated_at = CURRENT_TIMESTAMP
  RETURNING id
"

db_result <- dbGetQuery(con, query, params = list(
  country_id, subject_id, grade_id, final_result, filename
))

cat("  ✅ Bazaya yazıldı, ID:", db_result$id, "\n\n")

disconnect_db(con)

# YEKUN
total_time <- as.numeric(difftime(Sys.time(), start_time, units = "secs"))

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   ✅ KURRİKULUM UĞURLA YARADILDI                          ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("📊 YEKUN MƏLUMAT:\n\n")
cat("  ⏱️  Ümumi müddət:", round(total_time/60, 1), "dəqiqə\n")
cat("  📁 Fayl yeri:", filepath, "\n")
cat("  📏 Ölçü:", round(file_size/1024, 1), "KB\n")
cat("  💾 Baza ID:", db_result$id, "\n")
cat("  🕐 Bitmə vaxtı:", format(Sys.time(), "%H:%M:%S"), "\n\n")

cat("✅ 1-ci sinif Riyaziyyat üçün Standart və Kurrikulum hazırdır!\n\n")
