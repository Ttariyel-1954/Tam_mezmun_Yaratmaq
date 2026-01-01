# =====================================================
# Standartları PostgreSQL-ə Import Etmək
# =====================================================

source("00_database_connection.R")

library(DBI)
library(RPostgres)
library(tidyverse)

# Standart faylını oxumaq və import etmək
import_standard_file <- function(con, file_path, country_code, subject_code, grade_num) {
  
  if (!file.exists(file_path)) {
    cat("❌ Fayl tapılmadı:", file_path, "\n")
    return(FALSE)
  }
  
  cat("📄 Fayl oxunur:", basename(file_path), "\n")
  
  # Markdown faylını oxumaq
  content <- readLines(file_path, warn = FALSE, encoding = "UTF-8")
  standard_text <- paste(content, collapse = "\n")
  
  # Bazaya yazmaq
  tryCatch({
    # ID-ləri tapmaq
    country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = $1", 
                            params = list(country_code))$id[1]
    subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                            params = list(subject_code))$id[1]
    grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1", 
                          params = list(grade_num))$id[1]
    
    query <- "
      INSERT INTO standards (country_id, subject_id, grade_id, standard_text, document_source)
      VALUES ($1, $2, $3, $4, $5)
      ON CONFLICT (country_id, subject_id, grade_id) 
      DO UPDATE SET 
        standard_text = EXCLUDED.standard_text,
        document_source = EXCLUDED.document_source,
        updated_at = CURRENT_TIMESTAMP
      RETURNING id
    "
    
    result <- dbGetQuery(con, query, params = list(
      country_id, subject_id, grade_id, standard_text, basename(file_path)
    ))
    
    cat("✅ Standart əlavə edildi. ID:", result$id, "\n")
    return(TRUE)
  }, error = function(e) {
    cat("❌ XƏTA:", e$message, "\n")
    return(FALSE)
  })
}

# LAYİHƏ 1-dən standartları import etmək
import_from_project1 <- function() {
  cat("\n=================================================\n")
  cat("LAYİHƏ 1: Standartları Import Edirik\n")
  cat("=================================================\n\n")
  
  con <- connect_db()
  if (is.null(con)) return(FALSE)
  
  # Outputs qovluğunu yoxlamaq
  outputs_dir <- "~/Desktop/Standart_bir_neçe_olke/outputs"
  outputs_dir <- path.expand(outputs_dir)
  
  if (!dir.exists(outputs_dir)) {
    cat("❌ Outputs qovluğu tapılmadı:", outputs_dir, "\n")
    disconnect_db(con)
    return(FALSE)
  }
  
  # Bütün .md faylları tapmaq
  md_files <- list.files(outputs_dir, pattern = "\\.md$", full.names = TRUE)
  
  if (length(md_files) == 0) {
    cat("⚠️ Heç bir markdown fayl tapılmadı\n")
    disconnect_db(con)
    return(FALSE)
  }
  
  cat("📋 Tapılan fayllar:", length(md_files), "\n\n")
  
  imported_count <- 0
  
  for (file in md_files) {
    filename <- basename(file)
    cat("-----------------------------------\n")
    cat("Fayl:", filename, "\n")
    
    # İlk öncə nümunəvi standart fayllarını import edək
    if (grepl("Numunevi_Standart", filename)) {
      
      # Sinif nömrəsini tapmaq
      grade_match <- str_extract(filename, "\\d+sinif")
      if (!is.na(grade_match)) {
        grade_num <- as.integer(str_extract(grade_match, "\\d+"))
        
        # Fənni tapmaq
        subject_match <- str_extract(filename, "Riyaziyyat|Fizika|Kimya")
        
        if (!is.na(subject_match)) {
          subject_code <- case_when(
            subject_match == "Riyaziyyat" ~ "MATH",
            subject_match == "Fizika" ~ "PHYS",
            subject_match == "Kimya" ~ "CHEM",
            TRUE ~ "MATH"
          )
          
          cat("  → Sinif:", grade_num, ", Fənn:", subject_code, "\n")
          
          success <- import_standard_file(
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
  }
  
  cat("\n=================================================\n")
  cat("✅ Import tamamlandı:", imported_count, "standart\n")
  cat("=================================================\n\n")
  
  disconnect_db(con)
  return(TRUE)
}

# Əsas funksiya
main <- function() {
  cat("\n")
  cat("╔════════════════════════════════════════════╗\n")
  cat("║   STANDARTLARIN İMPORTU                   ║\n")
  cat("║   ARTI - Tam Layihə                       ║\n")
  cat("╚════════════════════════════════════════════╝\n")
  
  cat("\nLayihə 1-dən standartlar import edilir...\n")
  import_from_project1()
  
  # Nəticəni yoxlamaq
  con <- connect_db()
  if (!is.null(con)) {
    cat("\n--- Bazadakı Standartlar ---\n")
    standards <- dbGetQuery(con, "
      SELECT c.name_az as olke, s.name_az as fenn, g.level_az as sinif,
             LENGTH(st.standard_text) as uzunluq,
             st.document_source as fayl
      FROM standards st
      JOIN countries c ON st.country_id = c.id
      JOIN subjects s ON st.subject_id = s.id
      JOIN grades g ON st.grade_id = g.id
      ORDER BY c.name_az, g.grade_number, s.name_az
    ")
    print(standards)
    disconnect_db(con)
  }
}

# İcra et
if (!interactive()) {
  main()
}
