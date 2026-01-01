# =====================================================
# Qabaqcıl Kurrikulum Yaratma Sistemi
# Multi-AI: Claude Sonnet 4.5, GPT-4o
# Beynəlxalq standartlar və tövsiyələr
# =====================================================

source("05_Scripts/00_database_connection.R")
source("05_Scripts/04_ai_functions.R")

library(DBI)
library(RPostgres)
library(tidyverse)
library(httr)
library(jsonlite)

# ═════════════════════════════════════════════════════
# GPT-4o API Funksiyaları
# ═════════════════════════════════════════════════════

get_openai_api_key <- function() {
  env_file <- "~/Desktop/Tam_laihe_SI/.env"
  env_file <- path.expand(env_file)
  
  api_key <- ""
  
  if (file.exists(env_file)) {
    env_vars <- readLines(env_file, warn = FALSE)
    key_line <- grep("OPENAI_API_KEY", env_vars, value = TRUE)
    if (length(key_line) > 0) {
      api_key <- sub(".*=\\s*", "", key_line[1])
      api_key <- gsub("[\"\']", "", api_key)
      api_key <- trimws(api_key)
    }
  }
  
  if (api_key == "") {
    api_key <- Sys.getenv("OPENAI_API_KEY")
  }
  
  return(api_key)
}

call_gpt4o_api <- function(prompt, system_prompt = NULL, model = "gpt-4o", 
                           max_tokens = 16000, temperature = 1.0) {
  
  api_key <- get_openai_api_key()
  
  if (api_key == "") {
    cat("⚠️  OpenAI API key tapılmadı. Yalnız Claude istifadə ediləcək.\n")
    return(NULL)
  }
  
  messages <- list()
  
  if (!is.null(system_prompt)) {
    messages <- append(messages, list(list(role = "system", content = system_prompt)))
  }
  
  messages <- append(messages, list(list(role = "user", content = prompt)))
  
  body <- list(
    model = model,
    messages = messages,
    max_tokens = max_tokens,
    temperature = temperature
  )
  
  cat("🤖 GPT-4o API-yə sorğu göndərilir...\n")
  cat("   Model:", model, "\n")
  cat("   Max tokens:", max_tokens, "\n\n")
  
  response <- tryCatch({
    POST(
      url = "https://api.openai.com/v1/chat/completions",
      add_headers(
        "Authorization" = paste("Bearer", api_key),
        "Content-Type" = "application/json"
      ),
      body = toJSON(body, auto_unbox = TRUE),
      encode = "raw"
    )
  }, error = function(e) {
    cat("❌ API Sorğusu Uğursuz:", e$message, "\n")
    return(NULL)
  })
  
  if (is.null(response)) return(NULL)
  
  if (status_code(response) != 200) {
    cat("❌ API Xətası. Status kod:", status_code(response), "\n")
    return(NULL)
  }
  
  result <- content(response, "parsed", encoding = "UTF-8")
  
  if (!is.null(result$choices) && length(result$choices) > 0) {
    text <- result$choices[[1]]$message$content
    cat("✅ Cavab alındı. Uzunluq:", nchar(text), "simvol\n\n")
    return(text)
  } else {
    cat("❌ Cavabda mətn tapılmadı\n")
    return(NULL)
  }
}

# ═════════════════════════════════════════════════════
# Sistem Promptları
# ═════════════════════════════════════════════════════

SYSTEM_PROMPT_COMPREHENSIVE <- "Sən Azərbaycan Respublikası üçün təhsil kurrikulumları hazırlayan beynəlxalq səviyyəli ekspert pedaqoqsan. 

Sənin ekspertizin:
- Beynəlxalq təhsil standartları (OECD, IEA, TIMSS, PISA)
- Müasir pedaqoji yanaşmalar və nəzəriyyələr
- Süni intellektin təhsildə tətbiqi
- Konstruktivist öyrənmə
- 21-ci əsr bacarıqları
- Universal Dizayn for Learning (UDL)
- Bloom taksonomiyası və Webb'in Bilik Dərinlik səviyyələri
- STEAM təhsili
- Kompetensiya əsaslı öyrənmə

Kurrikulumlar hazırlayarkən:
1. Müasir pedaqoji elmdən istifadə edirsən
2. Beynəlxalq standartlara uyğunlaşdırırsan
3. Azərbaycanın milli-mənəvi dəyərlərini qoruyrsan
4. Praktik və tətbiq edilə bilən yanaşma seçirsən
5. Müəllim və şagird üçün istifadəsi asan formatda təqdim edirsən
6. Dərslik yazılması üçün tam əlverişli struktur qurursan"

# ═════════════════════════════════════════════════════
# Beynəlxalq Tövsiyələr və Prinsiplər
# ═════════════════════════════════════════════════════

INTERNATIONAL_FRAMEWORK <- "
# BEYNƏLXALQ TƏHSİL ÇƏRÇİVƏSİ VƏ TÖVSİYƏLƏR

## 1. OECD Təhsil 2030 Çərçivəsi

**Əsas Kompetensiyalar:**
- Yeni dəyər yaratmaq
- Gərginlik və dilemmaları həll etmək
- Məsuliyyət götürmək

**Öyrənmə Kompası:**
- Anticipation (Qabaqcadan görə bilmə)
- Action (Fəaliyyət)
- Reflection (Düşünmə və təhlil)

## 2. UNESCO 21-ci Əsr Bacarıqları

**Dörd Sütun:**
- Learning to know (Bilməyi öyrənmək)
- Learning to do (Etməyi öyrənmək)
- Learning to be (Olmağı öyrənmək)
- Learning to live together (Birlikdə yaşamağı öyrənmək)

## 3. Partnership for 21st Century Learning (P21)

**4C Model:**
- Critical Thinking (Tənqidi düşüncə)
- Communication (Kommunikasiya)
- Collaboration (Əməkdaşlıq)
- Creativity (Yaradıcılıq)

## 4. TIMSS & PISA Assessment Çərçivələri

**Kognitiv Sahələr:**
- Knowing (Bilmək)
- Applying (Tətbiq etmək)
- Reasoning (Məntiqi əsaslandırma)

## 5. Webb's Depth of Knowledge (DOK)

**Səviyyələr:**
- Level 1: Recall (Xatırlama)
- Level 2: Skill/Concept (Bacarıq/Konsept)
- Level 3: Strategic Thinking (Strateji düşüncə)
- Level 4: Extended Thinking (Genişləndirilmiş düşüncə)

## 6. Bloom'un Yenilənmiş Taksonomiyası

**Kognitiv Proseslər:**
- Remember (Xatırlamaq)
- Understand (Anlamaq)
- Apply (Tətbiq etmək)
- Analyze (Təhlil etmək)
- Evaluate (Qiymətləndirmək)
- Create (Yaratmaq)

## 7. Universal Design for Learning (UDL)

**Üç Prinsip:**
- Təqdimat üçün çoxlu vasitələr
- Fəaliyyət və ifadə üçün çoxlu vasitələr
- Cəlb etmə üçün çoxlu vasitələr

## 8. Süni İntelligent Təhsildə

**Tətbiq Sahələri:**
- Fərdi öyrənmə yolları
- Adaptiv qiymətləndirmə
- Virtual köməkçilər və chatbotlar
- Məlumat analizi və proqnozlaşdırma
- Avtomatlaşdırılmış geri bildirmə
- Təhsil materiallarının yaradılması
- Virtual və artırılmış reallıq
"

# ═════════════════════════════════════════════════════
# 4 Əsas Kurrikulum Komponenti
# ═════════════════════════════════════════════════════

FOUR_COMPONENTS <- "
# KURRİKULUMUN DÖRD ƏSAS KOMPONENTİ

## 1. MƏQSƏD VƏ MÜNDƏRİCAT (What & Why)

**Nə öyrədirik və niyə?**

### 1.1. Ümumi Məqsədlər
- Fənnin əsas məqsədi və əhəmiyyəti
- Uzunmüddətli gözləntilər
- Fənnin digər fənlərlə əlaqəsi

### 1.2. Spesifik Öyrənmə Məqsədləri
- Hər vahid/mövzu üçün konkret məqsədlər
- SMART kriterilərinə uyğun (Specific, Measurable, Achievable, Relevant, Time-bound)
- Bloom taksonomiyasına uyğun səviyyələndirmə

### 1.3. Məzmun Standartları
- Əsas biliklər (Core Knowledge)
- Əsas bacarıqlar (Core Skills)
- Əsas anlayışlar (Big Ideas)
- Məzmun proqressiyası (ardıcıllıq)

### 1.4. Kompetensiyalar
- Fənn spesifik kompetensiyalar
- Kənar fənni kompetensiyalar (21st century skills)
- Dəyərlər və münasibətlər

## 2. TƏDRİS VƏ ÖYRƏNMƏ (How - Teaching)

**Necə öyrədirik?**

### 2.1. Pedaqoji Yanaşmalar
- Əsas tədris strategiyaları
- Differensiyalaşdırma metodları
- İnklyuziv təhsil yanaşmaları
- Konstruktivist yanaşmalar

### 2.2. Təlim Fəaliyyətləri
- Təqdimat fəaliyyətləri (Engage)
- Tədqiqat fəaliyyətləri (Explore)
- İzah fəaliyyətləri (Explain)
- Genişləndirmə fəaliyyətləri (Elaborate)
- Qiymətləndirmə fəaliyyətləri (Evaluate)
[5E Model]

### 2.3. Texnologiya İnteqrasiyası
- Digital alətlər və platformalar
- Süni intellekt tətbiqləri
- Virtual/Artırılmış reallıq
- Onlayn resurslar

### 2.4. Vaxt Planlaşdırması
- İllik plan (vahidlər)
- Aylıq/Həftəlik plan
- Dərs planları (təfərrüatlı)
- Çevik vaxt idarəsi

### 2.5. Resurslar və Materiallar
- Əsas dərslik və vəsaitlər
- Əlavə materiallar
- Manipulativlər və vizual vasitələr
- Onlayn resurslar

## 3. QİYMƏTLƏNDİRMƏ (How - Assessment)

**Öyrənməni necə ölçürük?**

### 3.1. Formativ Qiymətləndirmə (Assessment FOR Learning)
- Gündəlik yoxlamalar
- Sinifdaxili müşahidələr
- Sual-cavab texnikaları
- Kiçik testlər və tapşırıqlar
- Özünüqiymətləndirmə
- Həmyaşıdların qiymətləndirilməsi

### 3.2. Summativ Qiymətləndirmə (Assessment OF Learning)
- Vahid sonu testləri
- Layihələr və performans tapşırıqları
- Portfello qiymətləndirməsi
- Standartlaşdırılmış testlər
- Final imtahanlar

### 3.3. Qiymətləndirmə Kriteriləri
- Rubrikalar
- Performans indikatorları
- Uğur meyarları
- Proqressiya səviyyələri

### 3.4. Geri Bildirmə Mexanizmləri
- Konstruktiv geri bildirmə
- Vaxtında geri bildirmə
- Konkret və fəaliyyət yönümlü bildiriş

### 3.5. Məlumat İstifadəsi
- Öyrənmə məlumatlarının analizi
- Tədris praktikasının təkmilləşdirilməsi
- Şagird proqresinin izlənməsi

## 4. DƏSTƏK VƏ İNKİŞAF (Support & Development)

**Müəllim və şagirdləri necə dəstəkləyirik?**

### 4.1. Müəllim Peşəkar İnkişafı
- Təlim və vorkşoplar
- Metodiki materiallar
- Mentorluq proqramları
- Kollaborativ öyrənmə icmaları

### 4.2. Şagird Dəstəyi
- Əlavə dəstək strategiyaları
- Genişləndirmə imkanları
- Fərdi öyrənmə planları
- Psixoloji dəstək mexanizmləri

### 4.3. Ailə Cəlb Edilməsi
- Valideyn kommunikasiyası
- Ev-məktəb əlaqəsi
- Ailə fəaliyyətləri
- Evdə öyrənmə dəstəyi

### 4.4. İcma və Tərəfdaş Əlaqələri
- Yerli icma resursları
- Universitetlərlə əməkdaşlıq
- Biznes və sənaye əlaqələri
- Qeyri-hökumət təşkilatları

### 4.5. Davamlı Təkmilləşdirmə
- Kurrikulumun monitorinqi
- Təsirliliyin qiymətləndirilməsi
- Feedback və reviziya dövrləri
- İnnovasiya və yenilənmə
"

# ═════════════════════════════════════════════════════
# Multi-AI Kurrikulum Yaratma
# ═════════════════════════════════════════════════════

generate_curriculum_multi_ai <- function(con, subject_code, grade_num) {
  
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   MULTİ-AI KURRİKULUM YARATMA SİSTEMİ                     ║\n")
  cat("║   Claude Sonnet 4.5 + GPT-4o                              ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n\n")
  
  # Fənn və sinif məlumatı
  subject <- dbGetQuery(con, "SELECT name_az, name_en FROM subjects WHERE code = $1", 
                       params = list(subject_code))
  grade <- dbGetQuery(con, "SELECT level_az, level_en FROM grades WHERE grade_number = $1", 
                     params = list(grade_num))
  
  cat("📋 Parametrlər:\n")
  cat("   Fənn:", subject$name_az, "\n")
  cat("   Sinif:", grade$level_az, "\n")
  cat("   AI Modellər: Claude Sonnet 4.5, GPT-4o\n\n")
  
  # Azərbaycan standartını oxu
  cat("📖 ADDIM 1: Azərbaycan standartını oxuyuruq...\n")
  az_standard <- dbGetQuery(con, "
    SELECT standard_text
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
    cat("❌ Azərbaycan standartı tapılmadı!\n")
    return(NULL)
  }
  
  cat("✅ Standart oxundu\n\n")
  
  # Referans ölkələrin kurrikulumlarını oxu
  cat("📖 ADDIM 2: Referans ölkələrin kurrikulumlarını oxuyuruq...\n")
  
  reference_countries <- c("FI", "SG", "EE", "JP", "CA", "KR", "GB")
  reference_text <- ""
  found_count <- 0
  
  for (country_code in reference_countries) {
    cur <- dbGetQuery(con, "
      SELECT cr.curriculum_text, c.name_az
      FROM curricula cr
      JOIN countries c ON cr.country_id = c.id
      JOIN subjects s ON cr.subject_id = s.id
      JOIN grades g ON cr.grade_id = g.id
      WHERE c.code = $1 AND s.code = $2 AND g.grade_number = $3
    ", params = list(country_code, subject_code, grade_num))
    
    if (nrow(cur) > 0) {
      cat("  ✓", cur$name_az, "\n")
      reference_text <- paste0(reference_text, "\n### ", cur$name_az, "\n\n")
      
      # Uzun kurrikulumları qısalt
      curr_text <- cur$curriculum_text[1]
      if (nchar(curr_text) > 4000) {
        reference_text <- paste0(reference_text, substr(curr_text, 1, 4000), "\n[...qısaldılıb...]\n\n")
      } else {
        reference_text <- paste0(reference_text, curr_text, "\n\n")
      }
      found_count <- found_count + 1
    }
  }
  
  cat("\n  Tapıldı:", found_count, "/", length(reference_countries), "ölkə\n\n")
  
  # ƏSAS PROMPT - CLAUDE üçün
  cat("🤖 ADDIM 3: Claude Sonnet 4.5 ilə əsas kurrikulum yaradılır...\n\n")
  
  claude_prompt <- sprintf("
# TAPŞİRİIQ: ƏHATƏL VƏ MÜASIR KURRİKULUM HAZIRLAMAQ

## KONTEKST

Azərbaycan Respublikası üçün **%s fənni, %s** üçün beynəlxalq standartlara uyğun, 
müasir pedaqoji yanaşmalara əsaslanan və dərslik yazılması üçün tam əlverişli 
kurrikulum hazırlamalısan.

## ƏSAS MƏLUMATLAR

### 1. AZƏRBAYCAN STANDRTI (Əsas sənəd)

%s

### 2. BEYNƏLXALQ TƏHSİL ÇƏRÇİVƏSİ

%s

### 3. KURRİKULUM STRUKTURU (4 Komponent)

%s

### 4. REFERANS ÖLKƏLƏR

%s

## TƏLİMAT

Yuxarıdakı materialları **dərin təhlil edərək** aşağıdakı tələblərə uyğun kurrikulum hazırla:

**KRİTİK TƏLİMAT:**
1. DÖRD KOMPONENTİN HAMISI tam əhatə edilməlidir
2. Hər komponent üzrə konkret, tətbiq edilə bilən detallar olmalıdır
3. Dərslik yazıçıları üçün AÇIQ və İSTİFADƏYƏ HAZIP strukturdur
4. Süni intellektin təhsildə tətbiq imkanları mütləq əks etdirilməlidir
5. Beynəlxalq standartlar (PISA, TIMSS) nəzərə alınmalıdır
6. 21-ci əsr bacarıqları inteqrasiya edilməlidir
7. Bloom taksonomiyası və Webb DOK istifadə edilməlidir
8. Azərbaycan konteksti və milli dəyərlər qorunmalıdır

## FORMAT

Cavabını bu strukturda hazırla:
```markdown
# AZƏRBAYCAN RESPUBLİKASI
# %s FƏNNİ KURRİKULUMU
## %s

---

# GİRİŞ

## Fənnin Əhəmiyyəti
[Fənnin niyə vacib olduğu, real həyatda necə istifadə edildiyi]

## Kurrikulumun Prinsipləri
[Əsas pedaqoji prinsiplər]

## Beynəlxalq Uyğunluq
[PISA, TIMSS və digər beynəlxalq standartlara uyğunluq]

---

# KOMPONENT 1: MƏQSƏD VƏ MÜNDƏRİCAT

## 1.1. Ümumi Məqsədlər və Vizyiya

### İl Sonu Gözləntisi
[Şagirdlər il sonunda nə bilməli və bacarmalıdır?]

### Əsas Kompetensiyalar (21-ci əsr)
- **Tənqidi Düşüncə**: [Konkret]
- **Yaradıcılıq**: [Konkret]
- **Əməkdaşlıq**: [Konkret]
- **Kommunikasiya**: [Konkret]

## 1.2. Məzmun Standartları

### Böyük İdeyalar (Big Ideas)
1. [İdeya 1]: [İzah]
2. [İdeya 2]: [İzah]
[...]

### Əsas Biliklər (Core Knowledge)
| Billik Sahəsi | Detallar | Cognitive Level (Bloom) |
|--------------|----------|------------------------|
| [Sahə] | [Nə bilməlidirlər] | [Remember/Understand/Apply/...] |

### Əsas Bacarıqlar (Core Skills)
| Bacarıq | Təsvir | DOK Level |
|---------|--------|-----------|
| [Bacarıq] | [Təsvir] | [1/2/3/4] |

## 1.3. İllik Məzmun Xəritəsi

| Vahid | Ad | Həftə | Saat | Əsas Mövzular | Əsas Məqsədlər |
|-------|-----|-------|------|---------------|----------------|
| 1 | [Ad] | 1-4 | 12 | [Mövzular] | [Məqsədlər] |
| 2 | [Ad] | 5-9 | 15 | [Mövzular] | [Məqsədlər] |
[...]

---

# KOMPONENT 2: TƏDRİS VƏ ÖYRƏNMƏ

## 2.1. Pedaqoji Çərçivə

### Əsas Yanaşmalar
1. **Konstruktivist Öyrənmə**: [Necə tətbiq edilir]
2. **İnklyuziv Təhsil**: [UDL prinsipləri]
3. **STEAM İnteqrasiyası**: [Praktik nümunələr]

### Differensiyasiya Strategiyaları
- **Qabaqcıl şagirdlər**: [Strategiya]
- **Orta səviyyə**: [Strategiya]
- **Dəstəyə ehtiyacı olanlar**: [Strategiya]

## 2.2. VAHİDLƏR - Təfərrüatlı Dərs Planlaşdırması

### VAHİD 1: [Ad]

**Müddət**: X həftə (Y saat)  
**Böyük İdeya**: [İdeya]

#### Öyrənmə Məqsədləri
1. [Məqsəd 1] - Bloom: [Səviyyə], DOK: [Səviyyə]
2. [Məqsəd 2] - Bloom: [Səviyyə], DOK: [Səviyyə]

#### Dərs-dərs Planı

| Dərs | Mövzu | Fəaliyyətlər (5E Model) | Resurslar | Diferensiasiya |
|------|-------|------------------------|-----------|----------------|
| 1.1 | [Mövzu] | **Engage**: [Fəaliyyət]<br>**Explore**: [Fəaliyyət]<br>**Explain**: [Fəaliyyət]<br>**Elaborate**: [Fəaliyyət]<br>**Evaluate**: [Qiymətləndirmə] | [Materiallar] | [Necə] |
| 1.2 | [Mövzu] | [5E] | [Resurslar] | [Diferensiasiya] |

#### Ev Tapşırıqları
- Dərs 1.1: [Tapşırıq] - Məqsəd: [Məqsəd]
- Dərs 1.2: [Tapşırıq] - Məqsəd: [Məqsəd]

#### Vahid Layihəsi (Opsional)
**Layihə**: [Ad]  
**Təsvir**: [Təsvir]  
**Müddət**: [X həftə]  
**Qrupların ölçüsü**: [X şagird]

[Digər vahidlər üçün təkrarla - HƏR VAHİD üçün tam detallar]

## 2.3. Texnologiya və Süni İntellekt

### Digital Alətlər və Platformalar
| Alət/Platform | Məqsəd | İstifadə Tezliyi |
|---------------|--------|-----------------|
| [Alət] | [Nəyin öyrədilməsi] | [Həftəlik/Aylıq] |

### Süni İntelligent Tətbiqləri
1. **Adaptiv Öyrənmə**: [Konkret alətlər və necə istifadə edilir]
2. **Avtomatik Qiymətləndirmə**: [Konkret alətlər]
3. **Virtual Köməkçilər**: [Konkret tətbiqlər]
4. **AI-Generated Məzmun**: [Necə istifadə edilir]

### Virtual/Artırılmış Reallıq
[Konkret VR/AR tətbiqləri və dərslər]

---

# KOMPONENT 3: QİYMƏTLƏNDİRMƏ

## 3.1. Qiymətləndirmə Strategiyası

### Ümumi Yanaşma
[Assessment FOR, OF, AS Learning]

### Balans
- Formativ: X%%
- Summativ: Y%%

## 3.2. Formativ Qiymətləndirmə (Davamlı)

### Gündəlik Qiymətləndirmə
| Metod | Tezlik | Məqsəd | Alət |
|-------|--------|--------|------|
| [Metod] | [Hər dərs/Həftəlik] | [Məqsəd] | [Alət] |

### Vahid-daxili Yoxlamalar
[Hər vahid üçün kiçik testlər, performans tapşırıqları]

### Geri Bildirmə Protokolu
[Necə, nə vaxt, hansı formada verilir]

## 3.3. Summativ Qiymətləndirmə (Yekun)

### Vahid Sonu Qiymətləndirməsi

| Vahid | Qiymətləndirmə Növü | Çəki | Müddət | Formatı |
|-------|---------------------|------|--------|---------|
| 1 | [Test/Layihə/Performance] | X%% | Y dəq | [Formatı] |

### İl Sonu Qiymətləndirməsi
**Format**: [Təsvir]  
**Çəki**: X%%  
**Müddət**: Y saat

## 3.4. Qiymətləndirmə Rubrikaları

### Nümunə Rubrika - [Bacarıq/Məqsəd]

| Kriteriya | Əla (4) | Yaxşı (3) | Qənaətbəxş (2) | İnkişaf lazımdır (1) |
|-----------|---------|-----------|----------------|---------------------|
| [Kriteriya 1] | [Təsvir] | [Təsvir] | [Təsvir] | [Təsvir] |
| [Kriteriya 2] | [Təsvir] | [Təsvir] | [Təsvir] | [Təsvir] |

[Əsas bacarıqlar və məqsədlər üçün rubrikalar]

---

# KOMPONENT 4: DƏSTƏK VƏ İNKİŞAF

## 4.1. Müəllim üçün Dəstək

### Peşəkar İnkişaf Ehtiyacları
1. [Mövzu]: [Təlim növü]
2. [Mövzu]: [Vorkşop]

### Metodiki Materiallar
- [Material 1]: [Harada tapılır]
- [Material 2]: [Təsvir]

### Müəllim Icması
[Kollaborativ platformalar, mentorluq]

## 4.2. Şagird üçün Dəstək

### Əlavə Dəstək Resursları
- İntervensiya strategiyaları: [Detallar]
- Fərdi öyrənmə planları: [Şablon]
- Repetiturluq proqramları: [Strukturu]

### Genişləndirmə İmkanları
- Qabaqcıl mövzular: [Siyahı]
- Tədqiqat layihələri: [İdealar]
- Müsabiqələr: [Hansılar]

## 4.3. Ailə Cəlb Edilməsi

### Kommunikasiya Strategiyası
- Vaxt qrafiki: [Nə vaxt]
- Kanallar: [Email, SMS, Yığıncaqlar]
- Məzmun: [Nə haqqında məlumat verilir]

### Evdə Öyrənmə Dəstəyi
[Valideynlər üçün tövsiyələr, resurslar]

### Ailə Fəaliyyətləri
[Aylıq ailə-məktəb fəaliyyətləri]

## 4.4. İcma Əlaqələri

### Tərəfdaşlıq İmkanları
- Yerli icma: [Nə]
- Universitetlər: [Əməkdaşlıq]
- Şirkətlər: [Əlaqələr]

### Ekskursiyalar və Ziyarətlər
[İl boyu planlaşdırılmış ziyarətlər]

---

# ƏLAVƏLƏNo

## A. Resurslar Kataloqu

### Əsas Dərslik
**Ad**: [Ad]  
**Müəllif**: [Müəllif]  
**Nəşriyyat**: [Nəşriyyat]

### Əlavə Kitablar
1. [Kitab 1]
2. [Kitab 2]

### Onlayn Platformalar
1. [Platform]: [Link] - [Təsvir]
2. [Platform]: [Link] - [Təsvir]

### Manipulativlər və Materiallar
[Siyahı]

## B. Terminlər Lüğəti

| Termin | Azərbayca | İngilis | İzah |
|--------|-----------|---------|------|
| [Termin] | [AZ] | [EN] | [İzah] |

## C. Əlavə Oxu Materialları

### Müəllimlər üçün
1. [Mövzu]: [Məqalə/Kitab]

### Şagirdlər üçün
1. [Mövzu]: [Resurs]

## D. Yoxlama Siyahıları

### Dərs Hazırlığı Checklist
- [ ] Məqsədlər aydındır
- [ ] Materiallar hazırdır
- [ ] Diferensiasiya planlaşdırılıb
[...]

### Vahid Sonu Checklist
[...]

---

**Kurrikulum Versiyası**: 1.0  
**Hazırlanma Tarixi**: [Tarix]  
**Növbəti Yenilənmə**: [Tarix]  
**Əlaqə**: arti@edu.az
```

## VACIB QEYDLƏR

- HƏR vahid üçün DETALLI dərs planı
- HƏR fəaliyyət üçün KONKRET təlimat
- Süni intellekt tətbiqləri MÜHTƏMdir
- Dərslik yazıçıları üçün AÇIQ struktur
- Beynəlxalq standartlara UYĞUNLUQ
- Azərbaycan kontekstində REAL tətbiq

İndi yarat!
", 
  subject$name_az, grade$level_az,
  az_standard$standard_text[1],
  INTERNATIONAL_FRAMEWORK,
  FOUR_COMPONENTS,
  reference_text,
  subject$name_az, grade$level_az)
  
  # Claude ilə yarat
  claude_result <- call_claude_api(
    prompt = claude_prompt,
    system_prompt = SYSTEM_PROMPT_COMPREHENSIVE,
    max_tokens = 16000,
    temperature = 1.0
  )
  
  if (is.null(claude_result)) {
    cat("❌ Claude ilə yaradılmadı!\n")
    return(NULL)
  }
  
  # İsteğe bağlı: GPT-4o ilə təkmilləşdirmə/yoxlama
  cat("\n🤖 ADDIM 4: GPT-4o ilə təkmilləşdirmə (opsional)...\n\n")
  
  gpt_prompt <- sprintf("
Aşağıda Azərbaycan Respublikası üçün hazırlanmış %s kurrikulumu verilmişdir.

Sənin vəzifən bu kurrikulumu yoxlayıb aşağıdakı aspektlərdən təkmilləşdirməkdir:

1. **Süni İntellekt Tətbiqlərini** genişləndirmək
2. **21-ci əsr bacarıqlarını** daha konkret əks etdirmək
3. **Praktik nümunələri** əlavə etmək
4. **Dərslik yazıçıları üçün** daha istifadəyə hazır etmək

## Mövcud Kurrikulum:

%s

## Sənin Çıxışın:

Yalnız ƏSAS təkmilləşdirmə təkliflərini ver (tam kurrikulumu yenidən yazmağa ehtiyac yoxdur).
Formatı belə olsun:

**TƏKMİLLƏŞDİRMƏ TƏKLİFLƏRİ:**

### 1. Süni İntellekt
[Konkret əlavələr]

### 2. 21-ci əsr Bacarıqları
[Konkret əlavələr]

### 3. Praktik Nümunələr
[Əlavə edilməli konkret nümunələr]

### 4. Dərslik üçün Tövsiyələr
[Dərslik yazarkən nəzərə alınmalı məqamlar]
", 
  paste(subject$name_az, grade$level_az),
  claude_result)
  
  gpt_result <- call_gpt4o_api(
    prompt = gpt_prompt,
    system_prompt = "Sən təhsil texnologiyaları və müasir pedaqoji yeniliklər üzrə ekspertsen.",
    max_tokens = 4000
  )
  
  # Nəticələri birləşdir
  final_result <- claude_result
  
  if (!is.null(gpt_result)) {
    final_result <- paste0(final_result, "\n\n---\n\n# ƏLAVƏ TƏKMİLLƏŞDİRMƏLƏR (GPT-4o)\n\n", gpt_result)
    cat("✅ GPT-4o təkmilləşdirmələri əlavə edildi\n\n")
  }
  
  # Faylda saxla
  output_dir <- "~/Desktop/Tam_laihe_SI/03_Kurrikulumlar"
  output_dir <- path.expand(output_dir)
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  filename <- sprintf("Advanced_Kurrikulum_%s_%dsinif_%s.md", 
                     subject_code, grade_num, timestamp)
  filepath <- file.path(output_dir, filename)
  
  writeLines(final_result, filepath, useBytes = TRUE)
  cat("💾 Fayl saxlanıldı:", filename, "\n\n")
  
  # Bazaya yaz
  cat("💾 Bazaya yazılır...\n")
  
  country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
  subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                          params = list(subject_code))$id[1]
  grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1", 
                        params = list(grade_num))$id[1]
  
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
  
  cat("✅ Bazaya yazıldı. ID:", db_result$id, "\n\n")
  
  return(list(
    text = final_result,
    file_path = filepath,
    db_id = db_result$id
  ))
}

# ═════════════════════════════════════════════════════
# Əsas funksiya
# ═════════════════════════════════════════════════════

main <- function() {
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   QABAQCIL MULTİ-AI KURRİKULUM SİSTEMİ                    ║\n")
  cat("║   Claude Sonnet 4.5 + GPT-4o                              ║\n")
  cat("║   Beynəlxalq Standartlar + 4 Komponent                    ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n")
  
  con <- connect_db()
  if (is.null(con)) {
    cat("❌ Baza əlaqəsi qurulmadı!\n")
    return(FALSE)
  }
  
  result <- generate_curriculum_multi_ai(
    con = con,
    subject_code = "MATH",
    grade_num = 1
  )
  
  disconnect_db(con)
  
  if (!is.null(result)) {
    cat("\n")
    cat("╔════════════════════════════════════════════════════════════╗\n")
    cat("║   ✅ UĞURLU - QABAQCIL KURRİKULUM YARADILDI               ║\n")
    cat("╚════════════════════════════════════════════════════════════╝\n\n")
    cat("Fayl:", result$file_path, "\n")
    cat("Ölçü:", file.size(result$file_path), "bayt\n")
    cat("Baza ID:", result$db_id, "\n\n")
    return(TRUE)
  } else {
    cat("\n❌ Kurrikulum yaradılmadı!\n\n")
    return(FALSE)
  }
}

# İcra et
if (!interactive()) {
  main()
}
