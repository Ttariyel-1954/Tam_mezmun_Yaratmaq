# =====================================================
# Sistem Status Yoxlaması
# =====================================================

source("05_Scripts/00_database_connection.R")

library(DBI)
library(RPostgres)
library(tidyverse)

check_status <- function() {
  cat("\n")
  cat("╔════════════════════════════════════════════════════╗\n")
  cat("║   TAM LAYİHƏ - STATUS YOXLAMASI                   ║\n")
  cat("║   ARTI - Azərbaycan Təhsil Standartları           ║\n")
  cat("╚════════════════════════════════════════════════════╝\n\n")
  
  con <- connect_db()
  if (is.null(con)) return(FALSE)
  
  # 1. Ölkələr
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("1️⃣  ÖLKƏLƏR\n")
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  countries <- dbGetQuery(con, "SELECT code, name_az, specialty FROM countries ORDER BY education_rank")
  print(countries, row.names = FALSE)
  
  # 2. Siniflər və Fənlər
  cat("\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("2️⃣  SİNİFLƏR VƏ FƏNLƏR\n")
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  grades_count <- dbGetQuery(con, "SELECT COUNT(*) as say FROM grades")$say
  subjects_count <- dbGetQuery(con, "SELECT COUNT(*) as say FROM subjects")$say
  cat("Siniflər:", grades_count, "\n")
  cat("Fənlər:", subjects_count, "\n")
  
  # 3. Standartlar
  cat("\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("3️⃣  STANDARTLAR\n")
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  standards <- dbGetQuery(con, "
    SELECT c.name_az as Ölkə, s.name_az as Fənn, g.level_az as Sinif,
           LENGTH(st.standard_text) as Uzunluq
    FROM standards st
    JOIN countries c ON st.country_id = c.id
    JOIN subjects s ON st.subject_id = s.id
    JOIN grades g ON st.grade_id = g.id
    ORDER BY c.name_az, g.grade_number, s.name_az
  ")
  
  if (nrow(standards) > 0) {
    print(standards, row.names = FALSE)
  } else {
    cat("❌ Heç bir standart tapılmadı\n")
  }
  
  # 4. Kurrikulumlar
  cat("\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("4️⃣  KURRİKULUMLAR\n")
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  curricula <- dbGetQuery(con, "
    SELECT c.name_az as Ölkə, s.name_az as Fənn, g.level_az as Sinif,
           LENGTH(cr.curriculum_text) as Uzunluq
    FROM curricula cr
    JOIN countries c ON cr.country_id = c.id
    JOIN subjects s ON cr.subject_id = s.id
    JOIN grades g ON cr.grade_id = g.id
    ORDER BY c.name_az, g.grade_number, s.name_az
  ")
  
  if (nrow(curricula) > 0) {
    print(curricula, row.names = FALSE)
  } else {
    cat("❌ Heç bir kurrikulum tapılmadı\n")
  }
  
  # 5. Dərsliklər
  cat("\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("5️⃣  DƏRSLİKLƏR\n")
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  textbooks <- dbGetQuery(con, "
    SELECT c.name_az as Ölkə, s.name_az as Fənn, g.level_az as Sinif,
           LENGTH(tb.textbook_content) as Uzunluq
    FROM textbooks tb
    JOIN countries c ON tb.country_id = c.id
    JOIN subjects s ON tb.subject_id = s.id
    JOIN grades g ON tb.grade_id = g.id
    ORDER BY c.name_az, g.grade_number, s.name_az
  ")
  
  if (nrow(textbooks) > 0) {
    print(textbooks, row.names = FALSE)
  } else {
    cat("❌ Heç bir dərslik tapılmadı\n")
  }
  
  # Ümumi statistika
  cat("\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("📊 ÜMUMİ STATİSTİKA\n")
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("Ölkələr:      ", nrow(countries), "\n")
  cat("Siniflər:     ", grades_count, "\n")
  cat("Fənlər:       ", subjects_count, "\n")
  cat("Standartlar:  ", nrow(standards), "\n")
  cat("Kurrikulumlar:", nrow(curricula), "\n")
  cat("Dərsliklər:   ", nrow(textbooks), "\n")
  
  disconnect_db(con)
}

check_status()
