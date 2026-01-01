# =====================================================
# Manual Standart Əlavə Etmə Aləti
# =====================================================

source("05_Scripts/00_database_connection.R")

library(DBI)
library(RPostgres)
library(tidyverse)

# Standart əlavə et
add_standard_manually <- function(country_code, subject_code, grade_num, standard_text) {
  
  con <- connect_db()
  if (is.null(con)) return(FALSE)
  
  # ID-ləri tap
  country <- dbGetQuery(con, "SELECT id, name_az FROM countries WHERE code = $1", 
                       params = list(country_code))
  subject <- dbGetQuery(con, "SELECT id, name_az FROM subjects WHERE code = $1", 
                       params = list(subject_code))
  grade <- dbGetQuery(con, "SELECT id, level_az FROM grades WHERE grade_number = $1", 
                     params = list(grade_num))
  
  if (nrow(country) == 0 || nrow(subject) == 0 || nrow(grade) == 0) {
    cat("❌ Ölkə, fənn və ya sinif tapılmadı!\n")
    disconnect_db(con)
    return(FALSE)
  }
  
  cat("\n📝 Standart əlavə edilir:\n")
  cat("   Ölkə:", country$name_az, "(", country_code, ")\n")
  cat("   Fənn:", subject$name_az, "(", subject_code, ")\n")
  cat("   Sinif:", grade$level_az, "(", grade_num, ")\n")
  cat("   Uzunluq:", nchar(standard_text), "simvol\n\n")
  
  # Bazaya əlavə et
  query <- "
    INSERT INTO standards (country_id, subject_id, grade_id, standard_text, 
                          document_source, is_ai_generated)
    VALUES ($1, $2, $3, $4, 'Manual Input', FALSE)
    ON CONFLICT (country_id, subject_id, grade_id) 
    DO UPDATE SET 
      standard_text = EXCLUDED.standard_text,
      updated_at = CURRENT_TIMESTAMP
    RETURNING id
  "
  
  result <- dbGetQuery(con, query, params = list(
    country$id, subject$id, grade$id, standard_text
  ))
  
  cat("✅ Standart əlavə edildi. ID:", result$id, "\n")
  
  disconnect_db(con)
  return(TRUE)
}

# İnteraktiv əlavə etmə
interactive_add <- function() {
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   MANUAL STANDART ƏLAVƏ ETMƏ                              ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n\n")
  
  cat("Mövcud ölkələr: FI, SG, EE, JP, CA, KR, GB\n")
  cat("Fənn: MATH (Riyaziyyat)\n")
  cat("Sinif: 1\n\n")
  
  country_code <- readline(prompt = "Ölkə kodu (FI, SG, EE, JP, CA, KR, GB): ")
  
  cat("\n")
  cat("════════════════════════════════════════════════════════════\n")
  cat("Standart mətnini daxil edin.\n")
  cat("Bitdikdə boş sətir yazıb ENTER basın.\n")
  cat("════════════════════════════════════════════════════════════\n\n")
  
  lines <- character()
  repeat {
    line <- readline(prompt = "")
    if (line == "") break
    lines <- c(lines, line)
  }
  
  standard_text <- paste(lines, collapse = "\n")
  
  if (nchar(standard_text) < 50) {
    cat("\n❌ Standart çox qısadır! (minimum 50 simvol)\n")
    return(FALSE)
  }
  
  add_standard_manually(
    country_code = country_code,
    subject_code = "MATH",
    grade_num = 1,
    standard_text = standard_text
  )
}

# Fayldan oxuyub əlavə et
add_from_file <- function(filepath, country_code, subject_code = "MATH", grade_num = 1) {
  
  if (!file.exists(filepath)) {
    cat("❌ Fayl tapılmadı:", filepath, "\n")
    return(FALSE)
  }
  
  content <- readLines(filepath, warn = FALSE, encoding = "UTF-8")
  standard_text <- paste(content, collapse = "\n")
  
  add_standard_manually(
    country_code = country_code,
    subject_code = subject_code,
    grade_num = grade_num,
    standard_text = standard_text
  )
}

# Nümunə standartlar yaratmaq (sadələşdirilmiş)
create_sample_standards <- function() {
  
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   NÜMUNƏ STANDARTLAR YARADILIR                            ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n\n")
  
  cat("⚠️  QEYD: Bunlar sadələşdirilmiş nümunə standartlardır.\n")
  cat("    Real standartlar daha ətraflı olmalıdır.\n\n")
  
  # Sinqapur (SG)
  cat("1. Sinqapur standartı...\n")
  add_standard_manually(
    country_code = "SG",
    subject_code = "MATH",
    grade_num = 1,
    standard_text = "# SINQAPUR - 1-ci Sinif Riyaziyyat Standartı

## Əsas Məqsəd
Problem həll etmə bacarıqlarının inkişafı vasitəsilə riyazi düşüncənin formalaşdırılması.

## Məzmun Sahələri

### 1. Ədədlər (0-100)
- Ədədləri tanımaq, oxumaq və yazmaq
- Ədədləri müqayisə etmək (böyük, kiçik, bərabər)
- Təsviri və artan ardıcıllıqlar

### 2. Toplama və Çıxma (20-daxilində)
- Konkret obyektlərlə toplama
- Konkret obyektlərlə çıxma
- Sadə məsələləri həll etmə

### 3. Ölçü və Ölçmə
- Uzunluq müqayisəsi
- Kütlə müqayisəsi
- Tutum müqayisəsi

### 4. Həndəsə
- Əsas fiqurlar: dairə, kvadrat, düzbucaqlı, üçbucaq
- Fiqurların xassələri

## Qiymətləndirmə
Praktik tapşırıqlar və real həyat situasiyaları əsasında."
  )
  
  # Estoniya (EE)
  cat("2. Estoniya standartı...\n")
  add_standard_manually(
    country_code = "EE",
    subject_code = "MATH",
    grade_num = 1,
    standard_text = "# ESTONİYA - 1-ci Sinif Riyaziyyat Standartı

## Digital-First Yanaşma
Rəqəmsal alətlərlə riyazi bacarıqların inkişafı.

## Əsas Kompetensiyalar

### 1. Ədədlər və Hesablama (0-20)
- Ədəd anlayışı və vizual təmsil
- İnteraktiv oyunlarla toplama/çıxma
- Rəqəmsal platformalarda təcrübə

### 2. Məkan və Fiqurlar
- Virtual mühitdə həndəsi fiqurlar
- 2D və 3D obyektlərin tanınması
- İnteraktiv quruluşlar

### 3. Məntiq və Nümunələr
- Sadə nümunələri davam etdirmə
- Təsnifat və qruplaşdırma
- Kodlaşdırma elementləri

### 4. Məsələ Həlli
- Real həyat kontekstində məsələlər
- Kooperativ öyrənmə
- Digital alətlərlə həll yolları

## Texnologiya İnteqrasiyası
Tablet və interaktiv lövhələrdən istifadə."
  )
  
  # Yaponiya (JP)
  cat("3. Yaponiya standartı...\n")
  add_standard_manually(
    country_code = "JP",
    subject_code = "MATH",
    grade_num = 1,
    standard_text = "# YAPONİYA - 1-ci Sinif Riyaziyyat Standartı

## Əsas Prinsip
Dərindən anlama və mərhələli öyrənmə (Mastery Learning).

## Məzmun Blokları

### 1. Ədədlər və Hesablama
- 1-100 arasında ədədlər
- Onluq sistem anlayışı
- Toplama və çıxma (20-yə qədər)
- Məntiq zəncirlərinin qurulması

### 2. Miqdarlar və Ölçü
- Uzunluq (sm, m)
- Kütlə (qram, kiloqram)
- Vaxt (saat, dəqiqə)
- Pul (yen)

### 3. Həndəsə
- Düz xətt və əyri xətt
- Fiqurların təsviri və qurulması
- Simmetriya elementləri

### 4. Məsələ Həlli
- Addım-addım həll strategiyası
- Vizual təmsillər
- Yoxlama və özünütəhlil

## Pedaqoji Yanaşma
- Konkret → Vizual → Abstrakt
- Dərin anlama və təkrar
- Sinif müzakirələri"
  )
  
  # Kanada (CA)
  cat("4. Kanada standartı...\n")
  add_standard_manually(
    country_code = "CA",
    subject_code = "MATH",
    grade_num = 1,
    standard_text = "# KANADA - 1-ci Sinif Riyaziyyat Standartı

## İnklyuziv Yanaşma
Hər şagirdin uğuru üçün diferensiasiya və dəstək.

## Öyrənmə Nəticələri

### 1. Ədəd Hissi (0-100)
- Ədədlərin mənası
- Say və ardıcıllıq
- Təxmin və müqayisə
- Müxtəlif kontekstlərdə tətbiq

### 2. Əməliyyatlar
- Toplama strategiyaları
- Çıxma strategiyaları
- Əlaqələrin anlaşılması
- Sadə məsələlər

### 3. Ölçü
- Qeyri-standart vahidlərlə ölçmə
- Müqayisə və təsnifat
- Vaxt anlayışı
- Pul və dəyişiklik

### 4. Həndəsə və Məkan
- 2D və 3D fiqurlar
- Mövqe və istiqamət
- Nümunə və simmetriya

### 5. Məlumat və Ehtimal
- Sadə qrafiklər
- Məlumat toplama
- Nəticə çıxarma

## Diferensiasiya
Müxtəlif öyrənmə tərzi və tempinə uyğunlaşma."
  )
  
  # Cənubi Koreya (KR)
  cat("5. Cənubi Koreya standartı...\n")
  add_standard_manually(
    country_code = "KR",
    subject_code = "MATH",
    grade_num = 1,
    standard_text = "# CƏNUBİ KOREYA - 1-ci Sinif Riyaziyyat Standartı

## STEM və İnnovasiya
Erkən yaşlardan STEM bacarıqlarının formalaşdırılması.

## Əsas Sahələr

### 1. Ədədlər və Əməliyyatlar (0-100)
- Ədəd sisteminin əsasları
- Məntiqi düşüncə
- Toplama və çıxma
- Sadə tənliklər

### 2. Nümunələr və Funksiyalar
- Nümunələri tanıma
- Ardıcıllıqları davam etdirmə
- Əlaqələri müəyyənləşdirmə
- İlkin funksiya anlayışı

### 3. Ölçü və Məlumat
- Standart və qeyri-standart vahidlər
- Məlumat toplamaq
- Sadə cədvəllər
- Qrafik təmsil

### 4. Həndəsə
- 2D və 3D fiqurlar
- Konstruksiya və dizayn
- İlkin kodlaşdırma
- Robot texnologiyası ilə tanışlıq

## İnnovasiya
Texnologiya və STEM yanaşması."
  )
  
  # Böyük Britaniya (GB)
  cat("6. Böyük Britaniya standartı...\n")
  add_standard_manually(
    country_code = "GB",
    subject_code = "MATH",
    grade_num = 1,
    standard_text = "# BÖYÜK BRİTANİYA - 1-ci Sinif Riyaziyyat Standartı (Cambridge)

## Əsas Məqsəd
Riyazi düşüncənin və problem həll etmə bacarıqlarının sistematik inkişafı.

## Milli Kurikulum Tələbləri

### 1. Number and Place Value (0-100)
- Count, read and write numbers
- Identify one more/one less
- Number bonds to 20
- Ordinal numbers

### 2. Addition and Subtraction
- Add and subtract within 20
- Solve one-step problems
- Use concrete objects and pictorial representations
- Missing number problems

### 3. Multiplication and Division
- Count in multiples of 2, 5, 10
- Solve problems using arrays
- Equal groups

### 4. Fractions
- Recognise halves and quarters
- Find halves and quarters of objects and quantities

### 5. Measurement
- Compare and measure length, mass, volume
- Recognise coins and notes
- Tell time to hour and half hour

### 6. Geometry
- Recognise and name 2D and 3D shapes
- Describe position and direction

## Assessment
Continuous formative and end-of-year summative assessment."
  )
  
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   ✅ 6 ÖLKƏ STANDRTI ƏLAVƏ EDİLDİ                        ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n\n")
  
  return(TRUE)
}

# Əsas funksiya
main <- function() {
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   MANUAL STANDART ƏLAVƏ ETMƏ                              ║\n")
  cat("║   ARTI - Tam Layihə                                       ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n")
  
  create_sample_standards()
  
  # Status yoxla
  con <- connect_db()
  if (!is.null(con)) {
    cat("\n📊 Yenilənmiş Status:\n")
    cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    standards <- dbGetQuery(con, "
      SELECT c.code, c.name_az, s.name_az as fenn, g.level_az as sinif,
             LENGTH(st.standard_text) as uzunluq
      FROM standards st
      JOIN countries c ON st.country_id = c.id
      JOIN subjects s ON st.subject_id = s.id
      JOIN grades g ON st.grade_id = g.id
      WHERE s.code = 'MATH' AND g.grade_number = 1
      ORDER BY c.code
    ")
    print(standards, row.names = FALSE)
    
    cat("\n📈 Cəmi:", nrow(standards), "/8 ölkə\n")
    disconnect_db(con)
  }
}

# İcra et
if (!interactive()) {
  main()
}
