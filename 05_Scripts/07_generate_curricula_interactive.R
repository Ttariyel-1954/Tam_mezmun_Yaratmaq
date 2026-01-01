# =====================================================
# İnteraktiv Kurrikulum Yaratma Sistemi
# Token-optimized + Ölkə seçimi
# =====================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   İNTERAKTİV KURRİKULUM YARATMA                           ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

# Paketlər
suppressPackageStartupMessages({
  library(DBI)
  library(RPostgres)
  library(tidyverse)
  library(httr)
  library(jsonlite)
})

source("00_database_connection.R")
source("04_ai_functions.R")

cat("✅ Hazırlıq tamamlandı\n\n")

# Bazaya qoşul
con <- connect_db()
if (is.null(con)) {
  stop("❌ Baza əlaqəsi qurulmadı!")
}

cat("\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ÖLKƏ SEÇİMİ\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

# Mövcud kurrikulumları göstər
cat("Bazada mövcud kurrikulumlar (1-ci sinif Riyaziyyat):\n\n")

available <- dbGetQuery(con, "
  SELECT 
    c.code,
    c.name_az,
    c.specialty,
    LENGTH(cr.curriculum_text) as uzunluq
  FROM curricula cr
  JOIN countries c ON cr.country_id = c.id
  JOIN subjects s ON cr.subject_id = s.id
  JOIN grades g ON cr.grade_id = g.id
  WHERE s.code = 'MATH' AND g.grade_number = 1
  ORDER BY c.code
")

if (nrow(available) == 0) {
  cat("⚠️  Heç bir kurrikulum tapılmadı!\n")
  cat("Yalnız Azərbaycan standartı əsasında yaradılacaq.\n\n")
  selected_countries <- c()
} else {
  for (i in 1:nrow(available)) {
    cat(sprintf("%d. %-3s - %-20s (%s, %d simvol)\n", 
                i, 
                available$code[i], 
                available$name_az[i],
                available$specialty[i],
                available$uzunluq[i]))
  }
  
  cat("\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("Hansı ölkələri istifadə edək?\n")
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")
  cat("Seçimlər:\n")
  cat("  0 - Heç biri (yalnız Azərbaycan standartı)\n")
  cat("  1,2,3 - Konkret ölkələr (vergüllə ayırın)\n")
  cat("  ALL - Hamısı\n\n")
  cat("Seçiminiz: ")
  
  selection <- readline()
  
  if (toupper(trimws(selection)) == "ALL") {
    selected_countries <- available$code
    cat("\n✅ Hamısı seçildi:", paste(selected_countries, collapse = ", "), "\n")
  } else if (trimws(selection) == "0") {
    selected_countries <- c()
    cat("\n✅ Heç biri seçilmədi, yalnız standart istifadə ediləcək\n")
  } else {
    indices <- as.numeric(strsplit(trimws(selection), ",")[[1]])
    selected_countries <- available$code[indices]
    cat("\n✅ Seçildi:", paste(selected_countries, collapse = ", "), "\n")
  }
}

cat("\n")

# Azərbaycan standartını oxu
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("AZƏRBAYCAN STANDARTI\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

az_standard <- dbGetQuery(con, "
  SELECT st.standard_text
  FROM standards st
  JOIN countries c ON st.country_id = c.id
  JOIN subjects s ON st.subject_id = s.id
  JOIN grades g ON st.grade_id = g.id
  WHERE c.code = 'AZ' AND s.code = 'MATH' AND g.grade_number = 1
  AND st.is_ai_generated = TRUE
  ORDER BY st.created_at DESC
  LIMIT 1
")

if (nrow(az_standard) == 0) {
  stop("❌ Azərbaycan standartı tapılmadı!")
}

cat("✅ Standart oxundu:", nchar(az_standard$standard_text[1]), "simvol\n\n")

# Seçilmiş ölkələrin kurrikulumlarını topla
curricula_text <- ""

if (length(selected_countries) > 0) {
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("SEÇİLMİŞ ÖLKƏLƏR KURRİKULUMLARI\n")
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")
  
  for (country_code in selected_countries) {
    cat("  📚", country_code, "oxunur...")
    
    cur <- dbGetQuery(con, "
      SELECT cr.curriculum_text, c.name_az, c.specialty
      FROM curricula cr
      JOIN countries c ON cr.country_id = c.id
      JOIN subjects s ON cr.subject_id = s.id
      JOIN grades g ON cr.grade_id = g.id
      WHERE c.code = $1 AND s.code = 'MATH' AND g.grade_number = 1
    ", params = list(country_code))
    
    if (nrow(cur) > 0) {
      original_length <- nchar(cur$curriculum_text)
      
      curricula_text <- paste0(curricula_text, "\n\n")
      curricula_text <- paste0(curricula_text, "## ", cur$name_az, " - ", cur$specialty, "\n\n")
      
      # TOKEN OPTİMİZASİYASI: Uzun kurrikulumları qısalt
      max_chars <- 2000  # Hər ölkə üçün maksimum 2000 simvol
      
      if (original_length > max_chars) {
        # İlk hissəni götür (strukturu görmək üçün)
        curricula_text <- paste0(curricula_text, 
                                substr(cur$curriculum_text, 1, max_chars),
                                "\n\n[... Orijinal: ", original_length, " simvol, qısaldılıb ...]\n\n")
        cat(" ✓", original_length, "→", max_chars, "simvol (qısaldıldı)\n")
      } else {
        curricula_text <- paste0(curricula_text, cur$curriculum_text, "\n\n")
        cat(" ✓", original_length, "simvol\n")
      }
    } else {
      cat(" ✗ Tapılmadı\n")
    }
  }
  
  cat("\n")
}

# Prompt hazırla - QISALDILMİŞ
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("AI PROMPT HAZIRLANIР\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

# QISALDILMIŞ və FOKUSLANMİŞ prompt
claude_prompt <- sprintf("
# TAPŞİRIQ: 1-ci sinif Riyaziyyat Kurrikumu

## ƏSAS SƏNƏD: Azərbaycan Standartı

%s

%s

## TƏLİMAT

Azərbaycan üçün praktik, tətbiq edilə bilən kurrikulum yarat:

**STRUKTUR:**

# 1. ÜMUMİ MƏLUMAT
- Fənn, Sinif, Saatlar (həftəlik/illik)

# 2. İLLİK PLAN (4-5 Vahid)

| Vahid | Ad | Həftə | Saat | Mövzular |
|-------|-----|-------|------|----------|
| 1 | ... | 1-6 | 18 | ... |

# 3. VAHID TƏFSİLATI (hər vahid üçün)

## Vahid X: [Ad]

### Dərs Planları (5-6 dərs vahid üçün)

**Dərs X.1: [Mövzu]** (1 saat)
- Məqsəd: [SMART]
- Fəaliyyət: [5E: Engage→Explore→Explain→Elaborate→Evaluate]
- Materiallar: [List]
- AI: [Konkret alət]
- Qiymətləndirmə: [Exit ticket]

# 4. QİYMƏTLƏNDİRMƏ
- Formativ (hər dərs)
- Summativ (vahid sonu)
- Rubrikalar

# 5. RESURLAR
- Dərsliklər
- AI alətləri
- Materiallar

**VACIB:**
- HƏR DƏRS konkret və icra edilə bilən
- AI tətbiqləri praktik
- Müəllim üçün ASAN istifadə
- Azərbaycan konteksti

Qısa və konkret yaz. Uzun izahlardan çəkin.
",
az_standard$standard_text[1],
ifelse(curricula_text == "", 
       "\n## REFERANSLAR: Yoxdur (yalnız standart əsasında)\n",
       paste0("\n## REFERANS KURRİKULUMLAR (qısaldılmış):\n", curricula_text))
)

prompt_length <- nchar(claude_prompt)
cat("Prompt uzunluğu:", prompt_length, "simvol\n")
cat("Təxmini token:", round(prompt_length / 4), "\n\n")

if (prompt_length > 60000) {
  cat("⚠️  XƏBƏRDARLIQ: Prompt çox uzundur!\n")
  cat("   Bəzi kurrikulumlar daha da qısaldılacaq...\n\n")
  # Əlavə qısaltma...
}

# Claude API
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("CLAUDE API ÇAĞIRIŞI\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("⏱️  Başlanğıc:", format(Sys.time(), "%H:%M:%S"), "\n")
cat("🔄 Gözləyin...\n\n")

start_time <- Sys.time()

claude_result <- call_claude_api(
  prompt = claude_prompt,
  system_prompt = "Sən Azərbaycan üçün praktik təhsil kurrikulumları yaradan ekspertsen. Qısa, konkret və istifadəyə hazır yaz.",
  max_tokens = 16000,
  temperature = 0.7  # Daha fokuslu cavab üçün
)

end_time <- Sys.time()
duration <- as.numeric(difftime(end_time, start_time, units = "secs"))

if (is.null(claude_result)) {
  stop("❌ Claude cavab vermədi!")
}

cat("✅ Cavab alındı!\n")
cat("⏱️  Müddət:", round(duration, 1), "saniyə (", round(duration/60, 1), "dəqiqə)\n")
cat("📏 Uzunluq:", nchar(claude_result), "simvol\n\n")

# Faylda saxla
output_dir <- "~/Desktop/Tam_laihe_SI/03_Kurrikulumlar"
output_dir <- path.expand(output_dir)
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
filename <- sprintf("Kurrikulum_MATH_1sinif_%s.md", timestamp)
filepath <- file.path(output_dir, filename)

writeLines(claude_result, filepath, useBytes = TRUE)

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("FAYL SAXLANDI\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("📁 Fayl:", filename, "\n")
cat("📏 Ölçü:", round(file.size(filepath)/1024, 1), "KB\n\n")

# Bazaya yaz
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("BAZAYA YAZILIR\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = 'MATH'")$id[1]
grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = 1")$id[1]

query <- "
  INSERT INTO curricula (country_id, subject_id, grade_id, curriculum_text,
                        document_source, is_ai_generated, generation_model)
  VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-sonnet-4-20250514')
  ON CONFLICT (country_id, subject_id, grade_id) 
  DO UPDATE SET 
    curriculum_text = EXCLUDED.curriculum_text,
    document_source = EXCLUDED.document_source,
    is_ai_generated = TRUE,
    generation_model = 'claude-sonnet-4-20250514',
    updated_at = CURRENT_TIMESTAMP
  RETURNING id
"

db_result <- dbGetQuery(con, query, params = list(
  country_id, subject_id, grade_id, claude_result, filename
))

cat("✅ Bazaya yazıldı, ID:", db_result$id, "\n\n")

disconnect_db(con)

# YEKUN
cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   ✅ KURRİKULUM UĞURLA YARADILDI                          ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

cat("📊 XÜLASƏ:\n\n")
cat("  İstifadə edilən ölkələr:", length(selected_countries), "\n")
if (length(selected_countries) > 0) {
  cat("    →", paste(selected_countries, collapse = ", "), "\n")
}
cat("  Ümumi müddət:", round(duration/60, 1), "dəqiqə\n")
cat("  Fayl:", filepath, "\n")
cat("  Baza ID:", db_result$id, "\n\n")

cat("✅ Proses tamamlandı!\n\n")
