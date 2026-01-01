# =====================================================
# Dərslikləri PostgreSQL-ə Import Etmək
# =====================================================

source("00_database_connection.R")

library(DBI)
library(RPostgres)
library(tidyverse)

# Dərslik faylını oxumaq və import etmək
import_textbook_file <- function(con, file_path, country_code, subject_code, grade_num) {
  
  if (!file.exists(file_path)) {
    cat("❌ Fayl tapılmadı:", file_path, "\n")
    return(FALSE)
  }
  
  cat("📄 Fayl oxunur:", basename(file_path), "\n")
  
  # Faylı oxumaq
  tryCatch({
    # Markdown və ya mətn faylı
    content <- readLines(file_path, warn = FALSE, encoding = "UTF-8")
    textbook_content <- paste(content, collapse = "\n")
    
    # Bazaya yazmaq
    # ID-ləri tapmaq
    country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = $1", 
                            params = list(country_code))$id[1]
    subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                            params = list(subject_code))$id[1]
    grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1", 
                          params = list(grade_num))$id[1]
    
    query <- "
      INSERT INTO textbooks (country_id, subject_id, grade_id, textbook_content, document_source)
      VALUES ($1, $2, $3, $4, $5)
      ON CONFLICT (country_id, subject_id, grade_id) 
      DO UPDATE SET 
        textbook_content = EXCLUDED.textbook_content,
        document_source = EXCLUDED.document_source,
        updated_at = CURRENT_TIMESTAMP
      RETURNING id
    "
    
    result <- dbGetQuery(con, query, params = list(
      country_id, subject_id, grade_id, textbook_content, basename(file_path)
    ))
    
    cat("✅ Dərslik əlavə edildi. ID:", result$id, "\n")
    return(TRUE)
    
  }, error = function(e) {
    cat("❌ XƏTA:", e$message, "\n")
    return(FALSE)
  })
}

# LAYİHƏ 3-dən dərslikləri import etmək
import_from_project3 <- function() {
  cat("\n=================================================\n")
  cat("LAYİHƏ 3: Dərslikləri Import Edirik\n")
  cat("=================================================\n\n")
  
  con <- connect_db()
  if (is.null(con)) return(FALSE)
  
  # Output qovluğunu yoxlamaq
  output_dir <- "~/Desktop/Standart_books/output/generated_books"
  output_dir <- path.expand(output_dir)
  
  if (!dir.exists(output_dir)) {
    cat("❌ Output qovluğu tapılmadı:", output_dir, "\n")
    disconnect_db(con)
    return(FALSE)
  }
  
  # Bütün .md faylları tapmaq (rekursiv)
  md_files <- list.files(output_dir, pattern = "\\.md$", full.names = TRUE, recursive = TRUE)
  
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
    
    # Fayl adından məlumat çıxarmaq
    # Nümunə: Mathematics_Grade1_textbook.md və ya digər formatlar
    
    # Sinif nömrəsini tapmaq
    grade_match <- str_extract(filename, "Grade\\d+|\\d+sinif")
    
    if (!is.na(grade_match)) {
      grade_num <- as.integer(str_extract(grade_match, "\\d+"))
      
      # Fənni tapmaq
      subject_code <- case_when(
        grepl("Math", filename, ignore.case = TRUE) ~ "MATH",
        grepl("Riyaziyyat", filename, ignore.case = TRUE) ~ "MATH",
        grepl("Physics", filename, ignore.case = TRUE) ~ "PHYS",
        grepl("Fizika", filename, ignore.case = TRUE) ~ "PHYS",
        TRUE ~ "MATH"  # default
      )
      
      if (grade_num >= 1 && grade_num <= 11) {
        cat("  → Sinif:", grade_num, ", Fənn:", subject_code, "\n")
        
        # Azərbaycan üçün dərslik kimi saxlamaq
        success <- import_textbook_file(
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
  cat("✅ Import tamamlandı:", imported_count, "dərslik\n")
  cat("=================================================\n\n")
  
  disconnect_db(con)
  return(TRUE)
}

# Əsas funksiya
main <- function() {
  cat("\n")
  cat("╔════════════════════════════════════════════╗\n")
  cat("║   DƏRSLİKLƏRİN İMPORTU                    ║\n")
  cat("║   ARTI - Tam Layihə                       ║\n")
  cat("╚════════════════════════════════════════════╝\n")
  
  cat("\nLayihə 3-dən dərsliklər import edilir...\n")
  import_from_project3()
  
  # Nəticəni yoxlamaq
  con <- connect_db()
  if (!is.null(con)) {
    cat("\n--- Bazadakı Dərsliklər ---\n")
    textbooks <- dbGetQuery(con, "
      SELECT c.name_az as olke, s.name_az as fenn, g.level_az as sinif,
             LENGTH(tb.textbook_content) as uzunluq,
             tb.document_source as fayl
      FROM textbooks tb
      JOIN countries c ON tb.country_id = c.id
      JOIN subjects s ON tb.subject_id = s.id
      JOIN grades g ON tb.grade_id = g.id
      ORDER BY c.name_az, g.grade_number, s.name_az
    ")
    print(textbooks)
    disconnect_db(con)
  }
}

# İcra et
if (!interactive()) {
  main()
}
