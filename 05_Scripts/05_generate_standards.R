# =====================================================
# Avtomatik Standart Yaratma Sistemi
# =====================================================

source("05_Scripts/00_database_connection.R")
source("05_Scripts/04_ai_functions.R")

library(DBI)
library(RPostgres)
library(tidyverse)

# Sistem promptu
SYSTEM_PROMPT <- "Sən Azərbaycan Respublikası üçün təhsil standartları hazırlayan ekspert pedaqoqsan. Beynəlxalq təhsil sistemlərini dərindən bilirsən və Azərbaycanın milli-mənəvi dəyərlərini nəzərə alırsan. Cavablarını həmişə Azərbaycan dilində və professional şəkildə verirsən."

# Müəyyən ölkələr üçün standartları toplamaq
collect_country_standards <- function(con, country_codes, subject_code, grade_num) {
  
  cat("📚 Standartlar toplanır...\n")
  cat("   Ölkələr:", paste(country_codes, collapse = ", "), "\n")
  cat("   Fənn:", subject_code, "\n")
  cat("   Sinif:", grade_num, "\n\n")
  
  standards_text <- ""
  
  for (country_code in country_codes) {
    # Standartı oxu
    std <- dbGetQuery(con, "
      SELECT st.standard_text, c.name_az, c.name_en, c.specialty
      FROM standards st
      JOIN countries c ON st.country_id = c.id
      JOIN subjects s ON st.subject_id = s.id
      JOIN grades g ON st.grade_id = g.id
      WHERE c.code = $1 AND s.code = $2 AND g.grade_number = $3
    ", params = list(country_code, subject_code, grade_num))
    
    if (nrow(std) > 0) {
      cat("  ✓", std$name_az, "-", std$specialty, "\n")
      
      standards_text <- paste0(standards_text, "\n\n")
      standards_text <- paste0(standards_text, "═══════════════════════════════════════════════════\n")
      standards_text <- paste0(standards_text, "## ", std$name_az, " (", std$name_en, ")\n")
      standards_text <- paste0(standards_text, "**Xüsusiyyət:** ", std$specialty, "\n")
      standards_text <- paste0(standards_text, "═══════════════════════════════════════════════════\n\n")
      standards_text <- paste0(standards_text, std$standard_text, "\n")
    } else {
      cat("  ✗", country_code, "- standart tapılmadı\n")
    }
  }
  
  cat("\n")
  return(standards_text)
}

# Nümunəvi standart yaratmaq
generate_exemplary_standard <- function(con, subject_code, grade_num, 
                                       country_codes = c("FI", "SG", "EE", "JP", "CA", "KR", "GB")) {
  
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   NÜMUNƏVİ STANDART YARATMA                               ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n\n")
  
  # Fənn və sinif məlumatını al
  subject <- dbGetQuery(con, "SELECT name_az, name_en FROM subjects WHERE code = $1", 
                       params = list(subject_code))
  grade <- dbGetQuery(con, "SELECT level_az, level_en FROM grades WHERE grade_number = $1", 
                     params = list(grade_num))
  
  cat("📋 Parametrlər:\n")
  cat("   Fənn:", subject$name_az, "(", subject$name_en, ")\n")
  cat("   Sinif:", grade$level_az, "(", grade$level_en, ")\n")
  cat("   Ölkələr:", length(country_codes), "\n\n")
  
  # Standartları topla
  countries_data <- collect_country_standards(con, country_codes, subject_code, grade_num)
  
  if (nchar(countries_data) < 100) {
    cat("❌ Kifayət qədər standart tapılmadı!\n")
    return(NULL)
  }
  
  # Promptu hazırla
  prompt <- sprintf("
# TAPŞİRIQ: Nümunəvi Təhsil Standartı Yaratmaq

## Kontekst
Azərbaycan Respublikası üçün **%s fənni, %s** üçün nümunəvi təhsil standartı yaratmalısan.

## Əsas Məlumatlar

Aşağıda müxtəlif ölkələrin bu fənn və sinif üçün mövcud standartları verilmişdir:

%s

## Tapşırıq

Yuxarıdakı bütün standartları **dərin təhlil edərək**:

1. **Ən yaxşı elementləri** müəyyənləşdir
2. **Ümumi nümunələri və tendensiyaları** tap
3. **Azərbaycan kontekstinə** uyğunlaşdır
4. **Müasir pedaqoji yanaşmaları** nəzərə al

## Tələb olunan format

Cavabını aşağıdakı strukturda ver:
```markdown
# AZƏRBAYCAN RESPUBLİKASI - %s STANDRTI
## %s

### 1. ÜMUMİ MƏQSƏDİ VƏ VİZİYA

[Standartin əsas məqsədi və uzunmüddətli vizyonu]

### 2. ƏSAS KOMPETENSİYALAR

#### 2.1. Bilik və Anlama
- [Konkret bilik və anlama məqsədləri]

#### 2.2. Bacarıqlar və Tətbiq
- [Praktik bacarıqlar]

#### 2.3. Dəyərlər və Münasibətlər
- [Formalaşdırılacaq dəyərlər]

### 3. TƏDRİS MƏZMUNİ

#### 3.1. Əsas Mövzular
[Mövzuların siyahısı və qısa təsviri]

#### 3.2. Öyrənmə Nəticələri
[Hər mövzu üçün konkret nəticələr]

### 4. METODOLOGIYA VƏ YANAŞMALAR

[Tövsiyə olunan tədris metodları]

### 5. QİYMƏTLƏNDİRMƏ

#### 5.1. Formativ Qiymətləndirmə
[Davam edən qiymətləndirmə metodları]

#### 5.2. Summativ Qiymətləndirmə
[Yekun qiymətləndirmə]

### 6. RESURLAR VƏ DƏSTƏK

[Lazımi resurslar və dəstək materialları]

### 7. İNKLYUZİVLİK VƏ DİFFERENSİASİYA

[Müxtəlif tələbələr üçün uyğunlaşdırma]
```

## MÜHİM QEYDLƏR

- Azərbaycan dilində yaz
- Konkret və ölçülə bilən nəticələr ver
- Müasir pedaqoji yanaşmaları əks etdir
- Milli və mənəvi dəyərləri nəzərə al
- Beynəlxalq standartlara uyğun ol

İndi yarat!
", subject$name_az, grade$level_az, countries_data, subject$name_az, grade$level_az)
  
  # Claude API-yə sorğu göndər
  cat("🤖 AI ilə standart yaradılır...\n\n")
  
  result <- call_claude_api(
    prompt = prompt,
    system_prompt = SYSTEM_PROMPT,
    max_tokens = 16000,
    temperature = 1.0
  )
  
  if (is.null(result)) {
    cat("❌ Standart yaradılmadı!\n")
    return(NULL)
  }
  
  # Nəticəni faylda saxla
  output_dir <- "~/Desktop/Tam_laihe_SI/02_Standartlar"
  output_dir <- path.expand(output_dir)
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  filename <- sprintf("Numunevi_Standart_%s_%dsinif_%s.md", 
                     subject_code, grade_num, timestamp)
  filepath <- file.path(output_dir, filename)
  
  writeLines(result, filepath, useBytes = TRUE)
  cat("💾 Fayl saxlanıldı:", filename, "\n\n")
  
  # Bazaya yaz
  cat("💾 Bazaya yazılır...\n")
  
  country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
  subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                          params = list(subject_code))$id[1]
  grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1", 
                        params = list(grade_num))$id[1]
  
  query <- "
    INSERT INTO standards (country_id, subject_id, grade_id, standard_text, 
                          document_source, is_ai_generated, generation_model)
    VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-sonnet-4-20250514')
    ON CONFLICT (country_id, subject_id, grade_id) 
    DO UPDATE SET 
      standard_text = EXCLUDED.standard_text,
      document_source = EXCLUDED.document_source,
      is_ai_generated = TRUE,
      generation_model = 'claude-sonnet-4-20250514',
      updated_at = CURRENT_TIMESTAMP
    RETURNING id
  "
  
  db_result <- dbGetQuery(con, query, params = list(
    country_id, subject_id, grade_id, result, filename
  ))
  
  cat("✅ Bazaya yazıldı. ID:", db_result$id, "\n")
  
  return(list(
    text = result,
    file_path = filepath,
    db_id = db_result$id
  ))
}

# Əsas funksiya
main <- function() {
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   AVTOMATK STANDART YARATMA SİSTEMİ                       ║\n")
  cat("║   ARTI - Tam Layihə                                       ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n")
  
  con <- connect_db()
  if (is.null(con)) {
    cat("❌ Baza əlaqəsi qurulmadı!\n")
    return(FALSE)
  }
  
  # 1-ci sinif Riyaziyyat üçün nümunəvi standart yarat
  result <- generate_exemplary_standard(
    con = con,
    subject_code = "MATH",
    grade_num = 1,
    country_codes = c("FI", "SG", "EE", "JP", "CA", "KR", "GB")
  )
  
  disconnect_db(con)
  
  if (!is.null(result)) {
    cat("\n")
    cat("╔════════════════════════════════════════════════════════════╗\n")
    cat("║   ✅ UĞURLU - STANDART YARADILDI                          ║\n")
    cat("╚════════════════════════════════════════════════════════════╝\n\n")
    cat("Fayl:", result$file_path, "\n")
    cat("Baza ID:", result$db_id, "\n\n")
    return(TRUE)
  } else {
    cat("\n❌ Standart yaradılmadı!\n\n")
    return(FALSE)
  }
}

# İcra et
if (!interactive()) {
  main()
}
