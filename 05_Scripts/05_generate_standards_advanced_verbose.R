# =====================================================
# Qabaqcıl Multi-AI Standart Yaratma Sistemi
# VERBOSEersiyası - Hər addım göstərilir
# =====================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   QABAQCIL STANDART YARATMA BAŞLAYIR                      ║\n")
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
source("05_Scripts/00_database_connection.R")

cat("  📂 04_ai_functions.R\n")
source("05_Scripts/04_ai_functions.R")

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

# ADDIM 5: Referans standartları topla
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 5: 7 ölkənin standartlarını toplayırıq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

country_codes <- c("FI", "SG", "EE", "JP", "CA", "KR", "GB")
standards_text <- ""
found_count <- 0

for (i in seq_along(country_codes)) {
  country_code <- country_codes[i]
  cat(sprintf("  [%d/%d] %s oxunur...", i, length(country_codes), country_code))
  
  std <- dbGetQuery(con, "
    SELECT st.standard_text, c.name_az, c.name_en, c.specialty
    FROM standards st
    JOIN countries c ON st.country_id = c.id
    JOIN subjects s ON st.subject_id = s.id
    JOIN grades g ON st.grade_id = g.id
    WHERE c.code = $1 AND s.code = $2 AND g.grade_number = $3
    AND st.is_ai_generated = FALSE
  ", params = list(country_code, subject_code, grade_num))
  
  if (nrow(std) > 0) {
    cat(" ✓", std$name_az, "-", nchar(std$standard_text), "simvol\n")
    
    standards_text <- paste0(standards_text, "\n\n")
    standards_text <- paste0(standards_text, "═══════════════════════════════════════════════════\n")
    standards_text <- paste0(standards_text, "## ", std$name_az, " (", std$name_en, ")\n")
    standards_text <- paste0(standards_text, "**Xüsusiyyət:** ", std$specialty, "\n")
    standards_text <- paste0(standards_text, "═══════════════════════════════════════════════════\n\n")
    standards_text <- paste0(standards_text, std$standard_text, "\n")
    
    found_count <- found_count + 1
  } else {
    cat(" ✗ Tapılmadı\n")
  }
}

cat("\n  Cəmi:", found_count, "/", length(country_codes), "ölkə tapıldı\n\n")

if (found_count < 3) {
  cat("❌ XƏTA: Kifayət qədər standart tapılmadı!\n")
  disconnect_db(con)
  quit(status = 1)
}

# ADDIM 6: Claude promptunu hazırla
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 6: AI promptunu hazırlayırıq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

# Sadələşdirilmiş prompt (çox uzun olduğu üçün)
claude_prompt <- sprintf("
# TAPŞİRIQ: Azərbaycan üçün %s fənni, %s üçün ƏHATƏLI təhsil standartı hazırla.

## REFERANS STANDARTLAR:
%s

## TƏLƏBLƏR:
1. Beynəlxalq standartlara uyğun (PISA, TIMSS, OECD)
2. 21-ci əsr bacarıqları (4Cs)
3. Süni intellekt tətbiqləri
4. Dərslik və kurrikulum yazılması üçün hazır
5. Azərbaycan konteksti

## FORMAT:
```markdown
# AZƏRBAYCAN RESPUBLİKASI - %s STANDARTI
## %s

### 1. VİZİYA VƏ MƏQSƏD
[Ətraflı izah]

### 2. ƏSAS KOMPETENSİYALAR
[21-ci əsr bacarıqları daxil olmaqla]

### 3. MƏZMUN STANDARTLARI
[Bloom və Webb DOK səviyyələri ilə]

### 4. PERFORMANS STANDARTLARI
[Ölçülə bilən məqsədlər]

### 5. QİYMƏTLƏNDİRMƏ
[Formativ və summativ]

### 6. TƏDRİS STRATEGİYALARI
[Pedaqoji yanaşmalar]

### 7. SÜNİ İNTELLEKT TƏTBİQLƏRİ
[AI alətləri və metodlar]

### 8. RESURLAR
[Materiallar və dəstək]

### 9. İNKLYUZİVLİK
[UDL prinsipləri]

### 10. AZƏRBAYCAN KONTEKSTİ
[Milli dəyərlər]
```

İndi ƏHATƏLI və ƏTRAFSIZ standart yarat!
", 
subject$name_az, grade$level_az,
standards_text,
subject$name_az, grade$level_az)

cat("  Prompt uzunluğu:", nchar(claude_prompt), "simvol\n\n")

# ADDIM 7: Claude API çağırışı
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 7: Claude Sonnet 4.5 API-yə sorğu göndəririk...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("  ⏱️  Başlanğıc:", format(Sys.time(), "%H:%M:%S"), "\n")
cat("  🔄 Gözləyin, AI işləyir...\n")
cat("  💡 Bu 2-5 dəqiqə çəkə bilər\n\n")

start_time <- Sys.time()

claude_result <- call_claude_api(
  prompt = claude_prompt,
  system_prompt = "Sən beynəlxalq səviyyəli təhsil standartları ekspertisən.",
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

# ADDIM 8: GPT-4o (opsional)
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 8: GPT-4o ilə təkmilləşdirmə (opsional)...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

# OpenAI API key yoxla
api_key_check <- get_openai_api_key()

if (api_key_check != "") {
  cat("  🔑 OpenAI API key tapıldı\n")
  cat("  🔄 GPT-4o çağırılır...\n\n")
  
  gpt_start <- Sys.time()
  
  # Qısa prompt GPT üçün
  gpt_prompt <- sprintf("
Azərbaycan üçün %s standartı aşağıdadır. 

YALNIZ əsas təkmilləşdirmə təkliflərini ver:
1. Süni intellekt tətbiqləri
2. 21-ci əsr bacarıqları
3. Dərslik üçün tövsiyələr

Standart:
%s

Qısa cavab (maksimum 2000 söz):
", subject$name_az, substr(claude_result, 1, 3000))
  
  gpt_result <- tryCatch({
    call_gpt_api(
      prompt = gpt_prompt,
      system_prompt = "Sən təhsil texnologiyaları ekspertisən.",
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
    cat("  ⚠️  GPT istifadə edilmədi\n\n")
    final_result <- claude_result
  }
} else {
  cat("  ℹ️  OpenAI API key tapılmadı, yalnız Claude istifadə edilir\n\n")
  final_result <- claude_result
}

# ADDIM 9: Faylda saxla
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 9: Nəticəni faylda saxlayırıq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

output_dir <- "~/Desktop/Tam_laihe_SI/02_Standartlar"
output_dir <- path.expand(output_dir)
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
filename <- sprintf("Advanced_Standard_%s_%dsinif_%s.md", 
                   subject_code, grade_num, timestamp)
filepath <- file.path(output_dir, filename)

writeLines(final_result, filepath, useBytes = TRUE)

file_size <- file.size(filepath)
cat("  📁 Fayl:", filename, "\n")
cat("  📏 Ölçü:", round(file_size/1024, 1), "KB\n")
cat("  📝 Sətir sayı:", length(readLines(filepath)), "\n\n")

# ADDIM 10: Bazaya yaz
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("ADDIM 10: PostgreSQL bazasına yazırıq...\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                        params = list(subject_code))$id[1]
grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1", 
                      params = list(grade_num))$id[1]

cat("  📊 IDs: country=", country_id, ", subject=", subject_id, ", grade=", grade_id, "\n")

query <- "
  INSERT INTO standards (country_id, subject_id, grade_id, standard_text,
                        document_source, is_ai_generated, generation_model)
  VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-sonnet-4-5 + gpt-4o')
  ON CONFLICT (country_id, subject_id, grade_id) 
  DO UPDATE SET 
    standard_text = EXCLUDED.standard_text,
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
cat("║   ✅ PROSES TAMAMLANDI                                    ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("📊 YEKUN MƏLUMAT:\n\n")
cat("  ⏱️  Ümumi müddət:", round(total_time/60, 1), "dəqiqə\n")
cat("  📁 Fayl yeri:", filepath, "\n")
cat("  📏 Ölçü:", round(file_size/1024, 1), "KB\n")
cat("  💾 Baza ID:", db_result$id, "\n")
cat("  🕐 Bitmə vaxtı:", format(Sys.time(), "%H:%M:%S"), "\n\n")

cat("✅ Standart uğurla yaradıldı!\n\n")
