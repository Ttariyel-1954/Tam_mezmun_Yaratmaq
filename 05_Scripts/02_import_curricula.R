# =====================================================
# Kurrikulumları PostgreSQL-ə Import Etmək
# =====================================================

source("00_database_connection.R")

library(DBI)
library(RPostgres)
library(tidyverse)
library(rvest)

# HTML kurrikulum faylını oxumaq və import etmək
import_curriculum_file <- function(con, file_path, country_code, subject_code, grade_num) {
  
  if (!file.exists(file_path)) {
    cat("❌ Fayl tapılmadı:", file_path, "\n")
    return(FALSE)
  }
  
  cat("📄 Fayl oxunur:", basename(file_path), "\n")
  
  # HTML faylını oxumaq
  tryCatch({
    html_content <- read_html(file_path, encoding = "UTF-8")
    
    # Mətn məzmununu çıxarmaq
    text_content <- html_content %>%
      html_nodes("body") %>%
      html_text() %>%
      str_squish()
    
    if (length(text_content) == 0 || nchar(text_content) < 100) {
      # Alternativ: bütün faylı oxumaq
      text_content <- readLines(file_path, warn = FALSE, encoding = "UTF-8") %>%
        paste(collapse = "\n")
    }
    
    # Bazaya yazmaq
    # ID-ləri tapmaq
    country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = $1", 
                            params = list(country_code))$id[1]
    subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                            params = list(subject_code))$id[1]
    grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1", 
                          params = list(grade_num))$id[1]
    
    query <- "
      INSERT INTO curricula (country_id, subject_id, grade_id, curriculum_text, document_source)
      VALUES ($1, $2, $3, $4, $5)
      ON CONFLICT (country_id, subject_id, grade_id) 
      DO UPDATE SET 
        curriculum_text = EXCLUDED.curriculum_text,
        document_source = EXCLUDED.document_source,
        updated_at = CURRENT_TIMESTAMP
      RETURNING id
    "
    
    result <- dbGetQuery(con, query, params = list(
      country_id, subject_id, grade_id, text_content, basename(file_path)
    ))
    
    cat("✅ Kurrikulum əlavə edildi. ID:", result$id, "\n")
    return(TRUE)
    
  }, error = function(e) {
    cat("❌ XƏTA:", e$message, "\n")
    return(FALSE)
  })
}

# LAYİHƏ 2-dən kurrikulumları import etmək
import_from_project2 <- function() {
  cat("\n=================================================\n")
  cat("LAYİHƏ 2: Kurrikulumları Import Edirik\n")
  cat("=================================================\n\n")
  
  con <- connect_db()
  if (is.null(con)) return(FALSE)
  
  # Exports qovluğunu yoxlamaq
  exports_dir <- "~/Desktop/Kurikulum_Duzelt/exports"
  exports_dir <- path.expand(exports_dir)
  
  if (!dir.exists(exports_dir)) {
    cat("❌ Exports qovluğu tapılmadı:", exports_dir, "\n")
    disconnect_db(con)
    return(FALSE)
  }
  
  # Bütün .html faylları tapmaq
  html_files <- list.files(exports_dir, pattern = "\\.html$", full.names = TRUE)
  
  if (length(html_files) == 0) {
    cat("⚠️ Heç bir HTML fayl tapılmadı\n")
    disconnect_db(con)
    return(FALSE)
  }
  
  cat("📋 Tapılan fayllar:", length(html_files), "\n\n")
  
  imported_count <- 0
  
  for (file in html_files) {
    filename <- basename(file)
    cat("-----------------------------------\n")
    cat("Fayl:", filename, "\n")
    
    # Fayl adından məlumat çıxarmaq
    # Nümunə: Riyaziyyat_1sinif_20251217_181354.html
    
    # Fənni tapmaq
    subject_match <- str_extract(filename, "^[A-Za-z]+")
    
    # Sinif nömrəsini tapmaq
    grade_match <- str_extract(filename, "\\d+sinif")
    
    if (!is.na(subject_match) && !is.na(grade_match)) {
      grade_num <- as.integer(str_extract(grade_match, "\\d+"))
      
      # Fənn kodunu təyin etmək
      subject_code <- case_when(
        subject_match == "Riyaziyyat" ~ "MATH",
        subject_match == "Fizika" ~ "PHYS",
        subject_match == "Kimya" ~ "CHEM",
        subject_match == "Biologiya" ~ "BIOL",
        subject_match == "nformatika" ~ "INFO",
        subject_match == "Azrbaycandili" ~ "AZLG",
        subject_match == "ngilisdili" ~ "ENGL",
        TRUE ~ NA_character_
      )
      
      if (!is.na(subject_code) && grade_num >= 1 && grade_num <= 11) {
        cat("  → Sinif:", grade_num, ", Fənn:", subject_code, "\n")
        
        # Azərbaycan üçün kurrikulum kimi saxlamaq
        success <- import_curriculum_file(
          con = con,
          file_path = file,
          country_code = "AZ",
          subject_code = subject_code,
          grade_num = grade_num
        )
        
        if (success) imported_count <- imported_count + 1
      }
    }
  }
  
  cat("\n=================================================\n")
  cat("✅ Import tamamlandı:", imported_count, "kurrikulum\n")
  cat("=================================================\n\n")
  
  disconnect_db(con)
  return(TRUE)
}

# Əsas funksiya
main <- function() {
  cat("\n")
  cat("╔════════════════════════════════════════════╗\n")
  cat("║   KURRİKULUMLARIN İMPORTU                 ║\n")
  cat("║   ARTI - Tam Layihə                       ║\n")
  cat("╚════════════════════════════════════════════╝\n")
  
  cat("\nLayihə 2-dən kurrikulumlar import edilir...\n")
  import_from_project2()
  
  # Nəticəni yoxlamaq
  con <- connect_db()
  if (!is.null(con)) {
    cat("\n--- Bazadakı Kurrikulumlar ---\n")
    curricula <- dbGetQuery(con, "
      SELECT c.name_az as olke, s.name_az as fenn, g.level_az as sinif,
             LENGTH(cr.curriculum_text) as uzunluq,
             cr.document_source as fayl
      FROM curricula cr
      JOIN countries c ON cr.country_id = c.id
      JOIN subjects s ON cr.subject_id = s.id
      JOIN grades g ON cr.grade_id = g.id
      ORDER BY c.name_az, g.grade_number, s.name_az
    ")
    print(curricula)
    disconnect_db(con)
  }
}

# İcra et
if (!interactive()) {
  main()
}
