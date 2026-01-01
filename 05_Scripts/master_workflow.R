# =====================================================
# ƏSAS İŞ AXINI - Tam Layihə
# Riyaziyyat 1-4 siniflər üçün
# =====================================================

source("05_Scripts/00_database_connection.R")

library(DBI)
library(RPostgres)
library(tidyverse)

cat("\n")
cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   TAM LAYİHƏ - ƏSAS İŞ AXINI                             ║\n")
cat("║   Riyaziyyat 1-4 Siniflər                                 ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

# Parametrlər
SUBJECT_CODE <- "MATH"
SUBJECT_NAME <- "Riyaziyyat"
GRADES <- 1:4
COUNTRIES <- c("FI", "SG", "EE", "JP", "CA", "KR", "GB")  # 7 ölkə (Azərbaycan xaric)

cat("📋 Proses Parametrləri:\n")
cat("   Fənn:", SUBJECT_NAME, "(", SUBJECT_CODE, ")\n")
cat("   Siniflər:", paste(GRADES, collapse = ", "), "\n")
cat("   Müqayisə ölkələri:", paste(COUNTRIES, collapse = ", "), "\n\n")

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("PROSES ADDMLARI:\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("ADDIM 1: 7 ölkənin standartlarını toplamaq\n")
cat("   → Manuel olaraq və ya API ilə toplanmalıdır\n")
cat("   → Hər ölkə üçün: FI, SG, EE, JP, CA, KR, GB\n")
cat("   → Hər sinif üçün: 1, 2, 3, 4\n")
cat("   → Bazaya yazmaq: standards cədvəlinə\n\n")

cat("ADDIM 2: LAYİHƏ 1 - Nümunəvi Standart yaratmaq\n")
cat("   → 7 ölkənin standartlarını oxumaq\n")
cat("   → AI (Claude Sonnet 4.5) ilə sintez etmək\n")
cat("   → Azərbaycan üçün nümunəvi standart yaratmaq\n")
cat("   → Nəticəni 02_Standartlar/ qovluğunda saxlamaq\n")
cat("   → Bazaya yazmaq (is_ai_generated = TRUE)\n\n")

cat("ADDIM 3: 7 ölkənin kurrikulumlarını toplamaq\n")
cat("   → Manuel olaraq və ya API ilə toplanmalıdır\n")
cat("   → Bazaya yazmaq: curricula cədvəlinə\n\n")

cat("ADDIM 4: LAYİHƏ 2 - Nümunəvi Kurrikulum yaratmaq\n")
cat("   → Yaradılmış standartı oxumaq\n")
cat("   → 7 ölkənin kurrikulumlarını oxumaq\n")
cat("   → AI ilə kurrikulum hazırlamaq\n")
cat("   → Nəticəni 03_Kurrikulumlar/ qovluğunda saxlamaq\n\n")

cat("ADDIM 5: 7 ölkənin dərsliklərini toplamaq\n")
cat("   → Manuel olaraq və ya API ilə toplanmalıdır\n")
cat("   → Bazaya yazmaq: textbooks cədvəlinə\n\n")

cat("ADDIM 6: LAYİHƏ 3 - Nümunəvi Dərslik yaratmaq\n")
cat("   → Yaradılmış standart və kurrikulumu oxumaq\n")
cat("   → 7 ölkənin dərsliklərini oxumaq\n")
cat("   → AI ilə dərslik hazırlamaq\n")
cat("   → Nəticəni 04_Derslikler/ qovluğunda saxlamaq\n\n")

cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

# İndiki vəziyyəti yoxlayaq
cat("📊 İNDİKİ VƏZİYYƏT:\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")

con <- connect_db()
if (!is.null(con)) {
  
  # Hər sinif üçün yoxla
  for (grade in GRADES) {
    cat("\n", grade, "-ci sinif:\n", sep = "")
    
    # Standartlar
    std_count <- dbGetQuery(con, "
      SELECT COUNT(*) as say
      FROM standards st
      JOIN subjects s ON st.subject_id = s.id
      JOIN grades g ON st.grade_id = g.id
      WHERE s.code = $1 AND g.grade_number = $2
    ", params = list(SUBJECT_CODE, grade))$say
    
    cat("  Standartlar: ", std_count, "/8 (Azərbaycan + 7 ölkə)\n", sep = "")
    
    # Kurrikulumlar
    cur_count <- dbGetQuery(con, "
      SELECT COUNT(*) as say
      FROM curricula cr
      JOIN subjects s ON cr.subject_id = s.id
      JOIN grades g ON cr.grade_id = g.id
      WHERE s.code = $1 AND g.grade_number = $2
    ", params = list(SUBJECT_CODE, grade))$say
    
    cat("  Kurrikulumlar: ", cur_count, "/8\n", sep = "")
    
    # Dərsliklər
    tb_count <- dbGetQuery(con, "
      SELECT COUNT(*) as say
      FROM textbooks tb
      JOIN subjects s ON tb.subject_id = s.id
      JOIN grades g ON tb.grade_id = g.id
      WHERE s.code = $1 AND g.grade_number = $2
    ", params = list(SUBJECT_CODE, grade))$say
    
    cat("  Dərsliklər: ", tb_count, "/8\n", sep = "")
  }
  
  disconnect_db(con)
}

cat("\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("NÖVBƏTI ADDIM:\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")
cat("1. Əvvəlcə 7 ölkənin standartlarını toplamalıyıq\n")
cat("2. Sonra LAYİHƏ 1-i işə salıb nümunəvi standart yaradaq\n")
cat("3. Ardınca kurrikulumlar və dərsliklər\n\n")

cat("Təklif:\n")
cat("  → İlk mərhələdə: 1-ci sinif Riyaziyyat üzərində test edək\n")
cat("  → Uğurlu olduqdan sonra: 2, 3, 4-cü sinifləri əlavə edək\n\n")
